import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Shared `<head>` favicon links and metadata.
List<Component> faviconHeadElements() => const [
  link(
    rel: 'apple-touch-icon',
    href: '/images/favicon/apple-touch-icon.png',
    attributes: {'sizes': '180x180'},
  ),
  link(
    rel: 'icon',
    type: 'image/png',
    href: '/images/favicon/favicon-32x32.png',
    attributes: {'sizes': '32x32'},
  ),
  link(
    rel: 'icon',
    type: 'image/png',
    href: '/images/favicon/favicon-16x16.png',
    attributes: {'sizes': '16x16'},
  ),
  link(
    rel: 'icon',
    type: 'image/x-icon',
    href: '/images/favicon/favicon.ico',
  ),
  link(
    rel: 'manifest',
    href: '/images/favicon/site.webmanifest',
  ),
  meta(name: 'msapplication-TileColor', content: '#da532c'),
  meta(name: 'theme-color', content: '#ffffff'),
];

/// Shared Bootstrap CSS, JS bundle, and Bootstrap Icons `<head>` elements.
List<Component> bootstrapHeadElements() => const [
  link(
    rel: 'stylesheet',
    href: 'https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha3/dist/css/bootstrap.min.css',
    attributes: {
      'integrity': 'sha384-KK94CHFLLe+nY2dmCWGMq91rCGa5gtU4mk92HdvYe+M/SXH301p5ILy+dN9+nJOZ',
      'crossorigin': 'anonymous',
    },
  ),
  script(
    src: 'https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha3/dist/js/bootstrap.bundle.min.js',
    attributes: {
      'integrity': 'sha384-ENjdO4Dr2bkBIFxQpeoTz1HIcje39Wm4jDKdf19U8gI4ddQ3GYNS7NTKfAdVQSZe',
      'crossorigin': 'anonymous',
    },
  ),
  link(
    rel: 'stylesheet',
    href: 'https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css',
  ),
];

/// Shared Google Analytics (gtag.js) `<head>` elements.
List<Component> googleAnalyticsHeadElements() => const [
  script(
    async: true,
    src: 'https://www.googletagmanager.com/gtag/js?id=G-HJSJBFPRFJ',
  ),
  script(
    content: '''
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());

  gtag('config', 'G-HJSJBFPRFJ');
''',
  ),
];

/// Shared RSS autodiscovery `<link>` element.
Component rssHeadLink() => const link(
  rel: 'alternate',
  type: 'application/rss+xml',
  href: '/rss_feed.xml',
  attributes: {'title': 'Blog | Flutter Bounty Hunters'},
);
