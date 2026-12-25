import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';

import '../components/blog_footer.dart';
import '../components/head_elements.dart';
import '../components/post_model.dart';
import '../components/social_bar.dart';

/// Layout for the blog homepage directory (`/`).
class HomeLayout implements PageLayout {
  const HomeLayout();

  @override
  Pattern get name => 'home';

  @override
  Component buildLayout(Page page, Component child) {
    final siteData = page.data.site;
    final pageData = page.data.page;

    final title = pageData['title']?.toString() ?? siteData['title']?.toString() ?? 'Blog | Flutter Bounty Hunters';
    final description = pageData['description']?.toString() ?? 'Blog for the Flutter Bounty Hunters';
    final siteUrl = siteData['url']?.toString() ?? 'https://blog.flutterbountyhunters.com';
    final ogImage =
        siteData['ogImage']?.toString() ??
        'https://firebasestorage.googleapis.com/v0/b/flutter-bounty-hunters.appspot.com/o/blog%2Fwebpage-header.png?alt=media&token=f1ee27e1-e7d2-4d17-aeef-90b4b915781b';
    final twitterSite = siteData['twitterSite']?.toString() ?? '@FlutterBounties';

    return Document(
      lang: 'en',
      title: title,
      viewport: 'width=device-width, initial-scale=1.0',
      head: [
        ...faviconHeadElements(),
        meta(attributes: {'property': 'og:type'}, content: 'website'),
        meta(attributes: {'property': 'og:title'}, content: title),
        meta(attributes: {'property': 'og:description'}, content: description),
        meta(attributes: {'property': 'og:image'}, content: ogImage),
        meta(attributes: {'property': 'og:url'}, content: siteUrl),
        const meta(name: 'twitter:card', content: 'summary_large_image'),
        meta(name: 'twitter:title', content: title),
        meta(name: 'twitter:description', content: description),
        meta(name: 'twitter:image', content: ogImage),
        meta(name: 'twitter:site', content: twitterSite),
        ...bootstrapHeadElements(),
        Style(styles: _styles),
        rssHeadLink(),
        ...googleAnalyticsHeadElements(),
      ],
      body: Builder(
        builder: (context) {
          final posts = BlogPostMeta.indexedPosts(context.pages);
          return main_([
            header([
              const img(src: '/images/branding/badge_256.png', alt: 'Flutter Bounty Hunters'),
              span(classes: 'brand-name', [Component.text('Flutter Bounty Hunters')]),
              h1([Component.text('Blog')]),
              const SocialBar(),
            ]),
            ol(
              classes: 'post-directory',
              [
                for (final post in posts) ...[
                  a(
                    href: post.url,
                    [
                      li([
                        div(
                          classes: 'post-synopsis',
                          [
                            if (post.previewImageUrl case final previewImageUrl?)
                              img(classes: 'preview-image', src: previewImageUrl, alt: post.title),
                            div(
                              classes: 'content',
                              [
                                span(classes: 'title', [Component.text(post.title)]),
                                if (post.formattedPublishDate case final date?)
                                  span(classes: 'publish-date above', [Component.text(date)]),
                                p(classes: 'description', [Component.text(post.description)]),
                                p([
                                  if (post.formattedPublishDate case final date?)
                                    span(classes: 'publish-date below', [Component.text(date)]),
                                  span(classes: 'permalink', [Component.text(post.url)]),
                                ]),
                              ],
                            ),
                          ],
                        ),
                      ]),
                    ],
                  ),
                  div(classes: 'divider', [const RawText('&nbsp;')]),
                ],
              ],
            ),
            const BlogFooter(),
          ]);
        },
      ),
    );
  }

  static List<StyleRule> get _styles => [
    ...BlogFooter.styles,
    css('html, body').styles(
      width: 100.percent,
      backgroundColor: const Color('#292929'),
    ),
    css('header', [
      css('&').styles(
        padding: Padding.only(top: 48.px, bottom: 48.px),
        backgroundColor: const Color('#2F2F2F'),
        textAlign: TextAlign.center,
      ),
      css('img').styles(
        display: Display.block,
        width: 164.px,
        margin: Margin.only(left: Unit.auto, right: Unit.auto, bottom: 24.px),
      ),
      css('.brand-name').styles(
        display: Display.block,
        margin: Margin.only(bottom: 12.px),
        color: const Color('#515151'),
        fontSize: 20.px,
        fontWeight: FontWeight.bold,
        textTransform: TextTransform.upperCase,
      ),
      css('h1').styles(
        margin: Margin.only(bottom: 36.px),
        color: Colors.white,
        fontSize: 48.px,
        fontWeight: FontWeight.bold,
        textTransform: TextTransform.upperCase,
      ),
    ]),
    css('.post-directory', [
      css('&').styles(
        maxWidth: 800.px,
        padding: Padding.zero,
        margin: Margin.only(top: 48.px, left: Unit.auto, right: Unit.auto),
        listStyle: ListStyle.none,
      ),
      css('a').styles(
        textDecoration: TextDecoration.none,
      ),
      css('li > .post-synopsis', [
        css('&').styles(
          display: Display.flex,
          padding: Padding.only(left: 36.px, right: 36.px, top: 24.px, bottom: 12.px),
          radius: BorderRadius.circular(4.px),
          flexDirection: FlexDirection.row,
          alignItems: AlignItems.start,
        ),
        css('&:hover').styles(
          backgroundColor: const Color.rgba(255, 255, 255, 0.02),
        ),
        css('img').styles(
          width: 128.px,
          margin: Margin.only(right: 48.px),
        ),
        css('.content', [
          css('&').styles(
            flex: Flex.auto,
          ),
          css('.title').styles(
            display: Display.block,
            margin: Margin.only(bottom: 24.px),
            color: Colors.white,
            fontSize: 48.px,
            fontWeight: FontWeight.bold,
            lineHeight: const Unit.expression('1.2'),
          ),
          css('.description').styles(
            display: Display.block,
            margin: Margin.only(bottom: 24.px),
            color: const Color('#CECECE'),
            fontSize: 24.px,
            lineHeight: const Unit.expression('1.6'),
          ),
          css('.publish-date', [
            css('&').styles(
              margin: Margin.only(right: 24.px),
              color: const Color('#858585'),
              fontSize: 16.px,
              fontWeight: FontWeight.bold,
            ),
            css('&.above').styles(
              display: Display.none,
            ),
            css('&.below').styles(
              display: Display.block,
            ),
          ]),
          css('.permalink').styles(
            color: const Color('#515151'),
            fontSize: 20.px,
            fontWeight: FontWeight.bold,
          ),
        ]),
      ]),
    ]),
    css('.divider').styles(
      width: 100.percent,
      height: 1.px,
      margin: Margin.only(top: 24.px, bottom: 24.px),
      backgroundColor: const Color('#444444'),
    ),
    css.media(MediaQuery.all(maxWidth: 599.px), [
      css('header').styles(
        width: 100.percent,
      ),
      css('.post-directory', [
        css('&').styles(
          width: 100.percent,
          maxWidth: const Unit.expression('none'),
          padding: Padding.only(left: 24.px, right: 24.px),
          margin: Margin.only(left: Unit.zero, right: Unit.zero),
        ),
        css('li > .post-synopsis', [
          css('&').styles(
            padding: Padding.only(left: Unit.zero, right: Unit.zero),
            flexDirection: FlexDirection.column,
          ),
          css('img').styles(
            width: 100.percent,
            margin: Margin.only(bottom: 24.px, right: Unit.zero),
          ),
          css('.content', [
            css('.title').styles(
              fontSize: 34.px,
            ),
            css('.publish-date', [
              css('&').styles(
                display: Display.block,
              ),
              css('&.above').styles(
                display: Display.block,
              ),
              css('&.below').styles(
                display: Display.none,
              ),
            ]),
          ]),
        ]),
      ]),
    ]),
  ];
}
