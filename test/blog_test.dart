import 'package:flutter_bounty_hunters_blog/components/post_model.dart';
import 'package:flutter_bounty_hunters_blog/loaders/blog_posts_loader.dart';
import 'package:flutter_bounty_hunters_blog/outputs/blog_rss_output.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:test/test.dart';

void main() {
  group('BlogPostsLoader', () {
    test('detects draft frontmatter accurately', () {
      expect(
        BlogPostsLoader.isDraftMarkdown('---\ntitle: WIP\ndraft: true\n---\nHello'),
        isTrue,
      );
      expect(
        BlogPostsLoader.isDraftMarkdown('---\r\ntitle: WIP\r\ndraft: true\r\n---\r\nHello'),
        isTrue,
      );
      expect(
        BlogPostsLoader.isDraftMarkdown('---\ntitle: Published\ndraft: false\n---\nHello'),
        isFalse,
      );
      expect(
        BlogPostsLoader.isDraftMarkdown('---\ntitle: Published\n---\nHello'),
        isFalse,
      );
      expect(
        BlogPostsLoader.isDraftMarkdown('# No frontmatter'),
        isFalse,
      );
    });

    test('loads posts onto root-level URLs and skips drafts by default', () async {
      final loader = BlogPostsLoader('content/posts');
      final routes = await loader.loadRoutes(PageConfig.all(), false);
      final paths = routes.whereType<Route>().map((r) => r.path).toSet();

      expect(paths, contains('/tailwind-comes-to-static-shock'));
      expect(paths, contains('/help-me-help-flutter'));
      expect(paths, contains('/the-builder-pattern-is-a-terrible-idea-for-your-widget-tree_original'));
      expect(paths, isNot(contains('/why-flutter-needs-to-be-able-to-build-ides')));
    });

    test('includes drafts when showDrafts is true', () async {
      final loader = BlogPostsLoader('content/posts', showDrafts: true);
      final routes = await loader.loadRoutes(PageConfig.all(), false);
      final paths = routes.whereType<Route>().map((r) => r.path).toSet();

      expect(paths, contains('/why-flutter-needs-to-be-able-to-build-ides'));
    });
  });

  group('BlogPostMeta', () {
    final siteData = <String, Object?>{
      'url': 'https://blog.flutterbountyhunters.com',
      'author': {
        'name': 'Matt Carroll',
        'role': 'Chief',
        'avatarUrl': 'https://example.com/avatar.png',
      },
    };

    Page makePage({
      required String url,
      required Map<String, Object?> pageData,
    }) {
      return Page(
        path: url == '/' ? 'index.md' : '${url.substring(1)}.md',
        url: url,
        content: '',
        initialData: {'page': pageData, 'site': siteData},
        config: const PageConfig(),
        loader: MemoryLoader(pages: const []),
      );
    }

    test('resolves author fallback, formatted date, and absolute social URLs', () {
      final relativeImagePost = BlogPostMeta.fromPage(
        makePage(
          url: '/what-belongs-in-flutter',
          pageData: {
            'title': 'What belongs in Flutter?',
            'description': 'Bounds of Flutter.',
            'publishDate': '2024-04-08',
            'headerImageUrl': '/images/posts/what-belongs-in-flutter/header.png',
          },
        ),
      );

      expect(relativeImagePost.formattedPublishDate, 'April 08, 2024');
      expect(relativeImagePost.author?.name, 'Matt Carroll');
      expect(relativeImagePost.author?.role, 'Chief');
      expect(
        relativeImagePost.absoluteHeaderImageUrl('https://blog.flutterbountyhunters.com'),
        'https://blog.flutterbountyhunters.com/images/posts/what-belongs-in-flutter/header.png',
      );
      expect(
        relativeImagePost.absoluteUrl('https://blog.flutterbountyhunters.com'),
        'https://blog.flutterbountyhunters.com/what-belongs-in-flutter',
      );

      final absoluteImagePost = BlogPostMeta.fromPage(
        makePage(
          url: '/we-launched-a-new-blog',
          pageData: {
            'title': 'We launched a new blog!',
            'headerImageUrl': 'https://firebasestorage.googleapis.com/header.png',
          },
        ),
      );
      expect(
        absoluteImagePost.absoluteHeaderImageUrl('https://blog.flutterbountyhunters.com'),
        'https://firebasestorage.googleapis.com/header.png',
      );
    });

    test('filters out home and shouldIndex:false pages and sorts newest first', () {
      final pages = [
        makePage(url: '/', pageData: {'title': 'Home', 'layout': 'home'}),
        makePage(url: '/older', pageData: {'title': 'Older', 'publishDate': '2022-11-22'}),
        makePage(url: '/newer', pageData: {'title': 'Newer', 'publishDate': '2024-06-24'}),
        makePage(
          url: '/unindexed',
          pageData: {'title': 'Unindexed', 'publishDate': '2024-07-01', 'shouldIndex': false},
        ),
      ];

      final indexed = BlogPostMeta.indexedPosts(pages);
      expect(indexed.map((p) => p.url).toList(), ['/newer', '/older']);
    });
  });

  group('BlogRssOutput', () {
    test('renders newest-first RSS 2.0 XML for indexed posts only', () {
      final siteData = <String, Object?>{
        'url': 'https://blog.flutterbountyhunters.com',
        'author': {'name': 'Matt Carroll', 'role': 'Chief', 'avatarUrl': 'https://example.com/a.png'},
      };

      Page makePage(String url, Map<String, Object?> pageData) => Page(
        path: url == '/' ? 'index.md' : '${url.substring(1)}.md',
        url: url,
        content: '',
        initialData: {'page': pageData, 'site': siteData},
        config: const PageConfig(),
        loader: MemoryLoader(pages: const []),
      );

      final indexPage = makePage('/', {'title': 'Home', 'layout': 'home', 'rss': false});
      final olderPost = makePage('/older', {
        'title': 'Older Post',
        'description': 'Older desc',
        'publishDate': '2023-01-10',
      });
      final newerPost = makePage('/newer', {
        'title': 'Newer Post',
        'description': 'Newer desc',
        'publishDate': '2024-06-24',
      });
      final unindexedPost = makePage('/unindexed', {
        'title': 'Hidden Post',
        'publishDate': '2024-07-01',
        'shouldIndex': false,
      });

      final rss = BlogRssOutput();
      final xml = rss.renderRssFeed(indexPage, [indexPage, olderPost, newerPost, unindexedPost]);

      expect(xml, contains('<rss version="2.0">'));
      expect(xml, contains('<title>Newer Post</title>'));
      expect(xml, contains('<title>Older Post</title>'));
      expect(xml, contains('<author>Matt Carroll</author>'));
      expect(xml, isNot(contains('Hidden Post')));
      expect(xml, isNot(contains('<title>Home</title>')));
      expect(xml.indexOf('Newer Post'), lessThan(xml.indexOf('Older Post')));
    });
  });
}
