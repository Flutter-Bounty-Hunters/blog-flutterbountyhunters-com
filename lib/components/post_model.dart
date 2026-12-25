import 'package:intl/intl.dart';
import 'package:jaspr_content/jaspr_content.dart';

/// Metadata for a blog post author.
class BlogAuthor {
  const BlogAuthor({
    required this.name,
    required this.role,
    required this.avatarUrl,
  });

  final String name;
  final String role;
  final String avatarUrl;

  static BlogAuthor? fromMap(Object? data) {
    if (data is! Map) return null;
    final name = data['name']?.toString();
    final role = data['role']?.toString();
    final avatarUrl = data['avatarUrl']?.toString();
    if (name == null || role == null || avatarUrl == null) return null;
    return BlogAuthor(name: name, role: role, avatarUrl: avatarUrl);
  }
}

/// Typed view over a blog post [Page]'s frontmatter and site defaults.
class BlogPostMeta {
  BlogPostMeta({
    required this.url,
    required this.title,
    required this.description,
    required this.publishDate,
    required this.headerImageUrl,
    required this.previewImageUrl,
    required this.author,
    required this.podcastEpisodeId,
    required this.shouldIndex,
    required this.includeInRss,
  });

  static final DateFormat _displayDateFormat = DateFormat('MMMM dd, yyyy', 'en_US');

  final String url;
  final String title;
  final String description;
  final DateTime? publishDate;
  final String? headerImageUrl;
  final String? previewImageUrl;
  final BlogAuthor? author;
  final String? podcastEpisodeId;
  final bool shouldIndex;
  final bool includeInRss;

  /// Returns the formatted publish date matching `MMMM dd, yyyy`, or `null` if unset.
  String? get formattedPublishDate {
    final date = publishDate;
    if (date == null) return null;
    return _displayDateFormat.format(date);
  }

  /// Resolves [headerImageUrl] to an absolute URL using [siteUrl] when needed.
  String? absoluteHeaderImageUrl(String siteUrl) {
    final image = headerImageUrl;
    if (image == null || image.isEmpty) return null;
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    final normalizedSite = siteUrl.endsWith('/') ? siteUrl.substring(0, siteUrl.length - 1) : siteUrl;
    final normalizedImage = image.startsWith('/') ? image : '/$image';
    return '$normalizedSite$normalizedImage';
  }

  /// Resolves [url] to a canonical absolute URL using [siteUrl].
  String absoluteUrl(String siteUrl) {
    final normalizedSite = siteUrl.endsWith('/') ? siteUrl.substring(0, siteUrl.length - 1) : siteUrl;
    final normalizedPath = url.startsWith('/') ? url : '/$url';
    return '$normalizedSite$normalizedPath';
  }

  /// Extracts [BlogPostMeta] from a [jaspr_content] [Page].
  factory BlogPostMeta.fromPage(Page page) {
    final pageData = page.data.page;
    final siteData = page.data.site;

    return BlogPostMeta(
      url: page.url,
      title: pageData['title']?.toString() ?? '',
      description: pageData['description']?.toString() ?? '',
      publishDate: parsePublishDate(pageData['publishDate']),
      headerImageUrl: pageData['headerImageUrl']?.toString(),
      previewImageUrl: pageData['previewImageUrl']?.toString(),
      author: BlogAuthor.fromMap(pageData['author']) ?? BlogAuthor.fromMap(siteData['author']),
      podcastEpisodeId: pageData['podcastEpisodeId']?.toString(),
      shouldIndex: pageData['shouldIndex'] != false,
      includeInRss: pageData['rss'] != false,
    );
  }

  /// Whether [page] represents a blog post rather than the home page.
  static bool isPostPage(Page page) {
    return page.url != '/' && page.data.page['layout'] != 'home';
  }

  /// Returns all indexed blog posts from [pages], sorted by [publishDate] descending.
  static List<BlogPostMeta> indexedPosts(Iterable<Page> pages) {
    final posts = pages
        .where(isPostPage)
        .map(BlogPostMeta.fromPage)
        .where((post) => post.shouldIndex)
        .toList();
    sortDescending(posts);
    return posts;
  }

  /// Sorts [posts] in-place by [publishDate] descending, with undated posts last.
  static void sortDescending(List<BlogPostMeta> posts) {
    posts.sort((a, b) {
      final aDate = a.publishDate;
      final bDate = b.publishDate;
      if (aDate == null && bDate == null) return a.title.compareTo(b.title);
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      final dateCmp = bDate.compareTo(aDate);
      if (dateCmp != 0) return dateCmp;
      return a.title.compareTo(b.title);
    });
  }

  /// Parses a frontmatter `publishDate` value (either [DateTime] or ISO-8601 [String]).
  static DateTime? parsePublishDate(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString().trim());
  }
}
