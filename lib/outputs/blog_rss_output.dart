import 'package:jaspr_content/jaspr_content.dart';

import '../components/post_model.dart';

/// Generates an RSS 2.0 feed for indexed blog posts at [outputPath].
class BlogRssOutput extends RSSOutput {
  BlogRssOutput({
    this.outputPath = '/rss_feed.xml',
    super.title = 'Blog | Flutter Bounty Hunters',
    super.description = 'The Flutter Bounty Hunters blog.',
    super.siteUrl = 'https://blog.flutterbountyhunters.com',
    super.language = 'en-us',
  }) : super(
         filter: RSSFilter.custom(_shouldIncludeInFeed),
         itemBuilder: _buildRssItem,
       );

  final String outputPath;

  @override
  String createRoute(String route) => outputPath;

  @override
  String renderRssFeed(Page page, List<Page> pages) {
    // RSSOutput reverses items when serializing, so sort oldest-first here
    // to emit newest posts at the top of the generated XML feed.
    final sortedOldestFirst = List<Page>.of(pages)..sort(_compareOldestFirst);
    return super.renderRssFeed(page, sortedOldestFirst);
  }

  static bool _shouldIncludeInFeed(Page page) {
    if (!BlogPostMeta.isPostPage(page)) return false;
    final meta = BlogPostMeta.fromPage(page);
    return meta.includeInRss && meta.shouldIndex;
  }

  static RSSItem _buildRssItem(Page page) {
    final meta = BlogPostMeta.fromPage(page);
    return RSSItem(
      title: meta.title,
      description: meta.description.isEmpty ? null : meta.description,
      pubDate: meta.publishDate?.toIso8601String(),
      author: meta.author?.name,
    );
  }

  static int _compareOldestFirst(Page a, Page b) {
    final aMeta = BlogPostMeta.fromPage(a);
    final bMeta = BlogPostMeta.fromPage(b);
    final aDate = aMeta.publishDate;
    final bDate = bMeta.publishDate;
    if (aDate == null && bDate == null) return aMeta.title.compareTo(bMeta.title);
    if (aDate == null) return -1;
    if (bDate == null) return 1;
    final dateCmp = aDate.compareTo(bDate);
    if (dateCmp != 0) return dateCmp;
    return aMeta.title.compareTo(bMeta.title);
  }
}
