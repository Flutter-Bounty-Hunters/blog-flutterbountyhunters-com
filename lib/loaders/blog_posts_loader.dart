import 'dart:async';

import 'package:file/file.dart';
import 'package:file/local.dart';
import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:path/path.dart' as p;
import 'package:watcher/watcher.dart';
import 'package:yaml/yaml.dart';

/// Loads blog post Markdown files from [directory] onto root-level URLs (`/<slug>`),
/// skipping posts marked `draft: true` unless [showDrafts] is enabled.
class BlogPostsLoader extends RouteLoaderBase<FilePageSource> {
  BlogPostsLoader(
    this.directory, {
    this.showDrafts = false,
    this.fileSystem = const LocalFileSystem(),
    super.debugPrint,
  });

  final String directory;
  final bool showDrafts;
  final FileSystem fileSystem;

  late final p.Context _pathContext = fileSystem.path;
  StreamSubscription<WatchEvent>? _watcherSub;

  @override
  Future<List<RouteBase>> loadRoutes(ConfigResolver resolver, bool eager) async {
    if (kDebugMode) {
      _watcherSub ??= DirectoryWatcher(directory).events.listen(_onFileEvent);
    }
    return super.loadRoutes(resolver, eager);
  }

  void _onFileEvent(WatchEvent event) {
    final path = _pathContext.join(directory, _pathContext.relative(event.path, from: directory));
    final existing = _sourceForFile(path);

    if (event.type == ChangeType.REMOVE) {
      if (existing != null) {
        removeSource(existing);
      }
      return;
    }

    final file = fileSystem.file(path);
    final shouldInclude = _shouldIncludeFile(file);

    if (!shouldInclude) {
      if (existing != null) {
        removeSource(existing);
      }
      return;
    }

    if (existing != null) {
      invalidateSource(existing);
    } else if (_createSource(file) case final source?) {
      addSource(source);
    }
  }

  @override
  @protected
  void onReassemble() {
    _watcherSub?.cancel();
    _watcherSub = null;
  }

  @override
  @protected
  Future<List<FilePageSource>> loadPageSources() async {
    final root = fileSystem.directory(directory);
    if (!await root.exists()) {
      return [];
    }

    final List<FilePageSource> result = [];
    for (final entry in root.listSync(recursive: true)) {
      if (entry is File) {
        if (_createSource(entry) case final source?) {
          result.add(source);
        }
      }
    }
    return result;
  }

  bool _shouldIncludeFile(File file) {
    if (!file.existsSync()) return false;
    final relativePath = _relativePosixPath(file);
    if (p.posix.extension(relativePath) != '.md') return false;
    if (p.posix.split(relativePath).any((s) => s.startsWith('_') || s.startsWith('.'))) {
      return false;
    }
    if (!showDrafts && isDraftMarkdown(file.readAsStringSync())) {
      return false;
    }
    return true;
  }

  FilePageSource? _createSource(File file) {
    if (!_shouldIncludeFile(file)) return null;
    final relativePath = _relativePosixPath(file);
    return FilePageSource(relativePath, file, this);
  }

  String _relativePosixPath(File file) {
    return p.posix.fromUri(
      _pathContext.toUri(_pathContext.relative(file.path, from: directory)),
    );
  }

  FilePageSource? _sourceForFile(String path) {
    for (final source in sources) {
      if (_pathContext.equals(source.file.path, path)) {
        return source;
      }
    }
    return null;
  }

  /// Returns `true` if [markdownContent] starts with YAML frontmatter containing `draft: true`.
  static bool isDraftMarkdown(String markdownContent) {
    final normalized = markdownContent.replaceAll('\r\n', '\n');
    if (!normalized.startsWith('---\n')) return false;
    final endIndex = normalized.indexOf('\n---', 4);
    if (endIndex == -1) return false;
    final frontmatter = normalized.substring(4, endIndex);
    try {
      final parsed = loadYaml(frontmatter);
      return parsed is YamlMap && parsed['draft'] == true;
    } catch (_) {
      return false;
    }
  }
}
