/// The entrypoint for the **server** environment.
///
/// The [main] method is executed during static site generation (`jaspr build`)
/// and local development (`jaspr serve`).
library;

import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:jaspr_content/theme.dart';

import 'layouts/home_layout.dart';
import 'layouts/post_layout.dart';
import 'loaders/blog_posts_loader.dart';
import 'main.server.options.dart';
import 'outputs/blog_rss_output.dart';

const bool _showDrafts = bool.fromEnvironment('SHOW_DRAFTS');

void main() {
  Jaspr.initializeApp(
    options: defaultServerOptions,
    useIsolates: false,
  );

  runApp(
    ContentApp.custom(
      eagerlyLoadAllPages: true,
      loaders: [
        FilesystemLoader(
          'content',
          filterExtensions: {'.md'},
          ignorePattern: RegExp(r'^posts/'),
        ),
        BlogPostsLoader(
          'content/posts',
          showDrafts: _showDrafts,
        ),
      ],
      configResolver: PageConfig.all(
        dataLoaders: [
          FilesystemDataLoader('content/_data'),
        ],
        parsers: const [
          MarkdownParser(),
        ],
        layouts: const [
          PostLayout(),
          HomeLayout(),
        ],
        secondaryOutputs: [
          BlogRssOutput(outputPath: '/rss_feed.xml'),
          BlogRssOutput(outputPath: '/rss.xml'),
        ],
        theme: const ContentTheme.none(),
      ),
    ),
  );
}
