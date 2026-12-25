import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';

import '../components/blog_footer.dart';
import '../components/head_elements.dart';
import '../components/post_model.dart';
import '../components/social_bar.dart';

/// Layout for individual blog post pages.
class PostLayout implements PageLayout {
  const PostLayout();

  @override
  Pattern get name => 'post';

  @override
  Component buildLayout(Page page, Component child) {
    final siteData = page.data.site;
    final siteUrl = siteData['url']?.toString() ?? 'https://blog.flutterbountyhunters.com';
    final twitterSite = siteData['twitterSite']?.toString() ?? '@FlutterBounties';
    final post = BlogPostMeta.fromPage(page);

    final socialTitle = '${post.title} | Blog | Flutter Bounty Hunters';
    final socialImage = post.absoluteHeaderImageUrl(siteUrl);
    final canonicalUrl = post.absoluteUrl(siteUrl);

    return Document(
      lang: 'en',
      title: post.title,
      viewport: 'width=device-width, initial-scale=1.0',
      head: [
        ...faviconHeadElements(),
        meta(attributes: {'property': 'og:type'}, content: 'website'),
        meta(attributes: {'property': 'og:title'}, content: socialTitle),
        meta(attributes: {'property': 'og:description'}, content: post.description),
        if (socialImage != null) meta(attributes: {'property': 'og:image'}, content: socialImage),
        meta(attributes: {'property': 'og:url'}, content: canonicalUrl),
        const meta(name: 'twitter:card', content: 'summary_large_image'),
        meta(name: 'twitter:title', content: socialTitle),
        meta(name: 'twitter:description', content: post.description),
        if (socialImage != null) meta(name: 'twitter:image', content: socialImage),
        meta(name: 'twitter:site', content: twitterSite),
        ...bootstrapHeadElements(),
        // Font Awesome
        const link(
          rel: 'stylesheet',
          href: 'https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css',
          attributes: {
            'integrity':
                'sha512-SnH5WK+bZxgPHs44uWIX+LLJAJ9/2PkPKZ5QiAj6Ta86w+fsb2TkcmfRyVX3pBnMFcV7oQPJkl9QevSCWr3W6A==',
            'crossorigin': 'anonymous',
            'referrerpolicy': 'no-referrer',
          },
        ),
        const link(href: '/styles/prism.css', rel: 'stylesheet'),
        Style(styles: _styles),
        rssHeadLink(),
        ...googleAnalyticsHeadElements(),
      ],
      body: main_([
        header([
          div(classes: 'app-bar', [
            a(href: '/', [
              const img(width: 48, src: '/images/branding/badge_64.png', alt: 'Flutter Bounty Hunters'),
            ]),
          ]),
          if (post.headerImageUrl case final headerImageUrl?)
            img(src: headerImageUrl, classes: 'header-image', alt: post.title),
          span(classes: 'brand-name', [Component.text('Blog - Flutter Bounty Hunters')]),
          h1([Component.text(post.title)]),
          if (post.formattedPublishDate case final date?)
            span(classes: 'publish-date', [Component.text(date)]),
          const SocialBar(),
          if (post.author case final author?)
            div(classes: 'author', [
              div(classes: 'author-row', [
                img(src: author.avatarUrl, classes: 'avatar', alt: author.name),
                div(classes: 'name-and-role', [
                  span(classes: 'name', [Component.text(author.name)]),
                  span(classes: 'role', [Component.text(author.role)]),
                ]),
              ]),
            ]),
          if (post.podcastEpisodeId case final podcastEpisodeId?)
            div(classes: 'podcast-player', [
              iframe(
                [],
                classes: 'podcast-player-iframe',
                src: 'https://player.captivate.fm/episode/$podcastEpisodeId',
                allow: 'clipboard-write',
                attributes: const {
                  'frameborder': 'no',
                  'scrolling': 'no',
                  'seamless': '',
                },
              ),
            ]),
        ]),
        article([child]),
        div(
          id: 'sponsorMe',
          [
            div(classes: 'divider', []),
            const img(
              src: 'https://avatars.githubusercontent.com/u/7259036?v=4',
              classes: 'avatar',
              alt: 'Matt Carroll',
            ),
            div(classes: 'message', [
              Component.text(
                'Did you find this helpful? Would you consider a monthly sponsorship so I can keep building Flutter and Dart tools?',
              ),
            ]),
            a(
              href: 'https://github.com/sponsors/matthew-carroll',
              target: Target.blank,
              classes: 'sponsor-button',
              [
                i(classes: 'fa-brands fa-github', []),
                Component.text(' Sponsor Me'),
              ],
            ),
          ],
        ),
        const BlogFooter(),
        const script(src: '/scripts/prism.js'),
      ]),
    );
  }

  static List<StyleRule> get _styles => [
    ...BlogFooter.styles,
    css('html, body', [
      css('&').styles(
        backgroundColor: const Color('#292929'),
      ),
      css('a').styles(
        color: const Color('#03A9F4'),
      ),
    ]),
    css('header', [
      css('&').styles(
        textAlign: TextAlign.center,
      ),
      css('.app-bar', [
        css('&').styles(
          padding: Padding.only(top: 8.px, bottom: 8.px),
          backgroundColor: const Color('#2D2D2D'),
          textAlign: TextAlign.center,
        ),
        css('img').styles(
          margin: Margin.all(Unit.auto),
        ),
      ]),
      css('.header-image').styles(
        maxHeight: 300.px,
        margin: Margin.only(top: 48.px, bottom: 48.px),
      ),
      css('.brand-name').styles(
        display: Display.block,
        margin: Margin.only(bottom: 12.px),
        color: const Color('#515151'),
        textAlign: TextAlign.center,
        fontSize: 24.px,
        fontWeight: FontWeight.bold,
        textTransform: TextTransform.upperCase,
      ),
      css('h1').styles(
        maxWidth: 800.px,
        padding: Padding.only(left: 24.px, right: 24.px),
        margin: Margin.all(Unit.auto),
        color: Colors.white,
        textAlign: TextAlign.center,
        fontFamily: const FontFamily.list([
          FontFamily('Poppins'),
          FontFamily('Verdana'),
          FontFamilies.sansSerif,
        ]),
        fontSize: 48.px,
        fontWeight: FontWeight.bold,
        lineHeight: const Unit.expression('1.1'),
      ),
      css('.publish-date').styles(
        display: Display.block,
        margin: Margin.only(top: 26.px, bottom: 36.px),
        color: const Color('#858585'),
        fontSize: 16.px,
        fontWeight: FontWeight.bold,
        textTransform: TextTransform.upperCase,
      ),
      css('.author', [
        css('&').styles(
          display: Display.block,
          margin: Margin.only(bottom: 48.px),
        ),
        css('.author-row').styles(
          display: Display.inlineFlex,
          textAlign: TextAlign.left,
          raw: {'flex-basis': 'content'},
        ),
        css('.avatar').styles(
          width: 42.px,
          height: 42.px,
          margin: Margin.only(right: 8.px),
          radius: BorderRadius.circular(21.px),
          backgroundColor: const Color('#222222'),
        ),
        css('.name').styles(
          display: Display.block,
          color: Colors.white,
          fontSize: 16.px,
        ),
        css('.role').styles(
          display: Display.block,
          color: Colors.red,
          fontSize: 14.px,
          fontWeight: FontWeight.bold,
        ),
      ]),
      css('.podcast-player', [
        css('&').styles(
          margin: Margin.only(left: Unit.auto, right: Unit.auto, bottom: 48.px),
          overflow: Overflow.hidden,
          radius: BorderRadius.circular(6.px),
        ),
        css('.podcast-player-iframe').styles(
          width: 500.px,
          height: 200.px,
        ),
      ]),
    ]),
    css('article', [
      css('&').styles(
        maxWidth: 800.px,
        padding: Padding.only(left: 24.px, right: 24.px),
        margin: Margin.all(Unit.auto),
        color: const Color('#CECECE'),
        fontFamily: const FontFamily.list([
          FontFamily('Montserrat'),
          FontFamily('Trebuchet MS'),
          FontFamily('Georgia'),
          FontFamilies.sansSerif,
        ]),
        fontSize: 18.px,
        lineHeight: const Unit.expression('2.0'),
      ),
      css('h2, h3, h4, h5, h6').styles(
        color: Colors.white,
        textAlign: TextAlign.left,
        fontFamily: const FontFamily.list([
          FontFamily('Poppins'),
          FontFamily('Verdana'),
          FontFamilies.sansSerif,
        ]),
        fontWeight: FontWeight.bold,
        lineHeight: const Unit.expression('1.4'),
        raw: {'text-wrap': 'balance'},
      ),
      css('h2').styles(
        margin: Margin.only(top: 96.px, bottom: 24.px),
        fontSize: 32.px,
      ),
      css('h3').styles(
        margin: Margin.only(top: 72.px, bottom: 24.px),
        fontSize: 26.px,
      ),
      css('h4').styles(
        margin: Margin.only(top: 72.px, bottom: 24.px),
        fontSize: 22.px,
      ),
      css('h5').styles(
        margin: Margin.only(top: 72.px, bottom: 24.px),
        fontSize: 18.px,
      ),
      css('h6').styles(
        margin: Margin.only(top: 72.px, bottom: 24.px),
        fontSize: 16.px,
      ),
      css('p code').styles(
        color: const Color('#AAAAAA'),
        fontFamily: const FontFamily.list([FontFamily('Fira Mono'), FontFamilies.monospace]),
        letterSpacing: 0.1.rem,
      ),
      css('li').styles(
        margin: Margin.only(bottom: 0.5.em),
      ),
      css('blockquote').styles(
        padding: Padding.only(left: 1.em),
        margin: Margin.only(top: 1.5.em, bottom: 1.5.em),
        border: const Border.only(left: BorderSide(color: Color('#44AAFF'), width: Unit.pixels(2))),
        fontStyle: FontStyle.italic,
      ),
      css('img').styles(
        width: 100.percent,
        margin: Margin.only(top: 1.em, bottom: 1.em),
      ),
      css('pre[class*=language-]', [
        css('&').styles(
          padding: Padding.all(2.em),
          margin: Margin.only(left: 2.em, right: 2.em, bottom: 3.em),
          border: Border.all(color: const Color.rgba(255, 255, 255, 0.05), width: 1.px),
          radius: BorderRadius.circular(8.px),
          shadow: BoxShadow.none,
          backgroundColor: const Color.rgba(255, 255, 255, 0.05),
        ),
        css('> code').styles(
          fontFamily: const FontFamily.list([FontFamily('Fira Code'), FontFamilies.monospace]),
          fontSize: 16.px,
          lineHeight: 1.5.em,
          textShadow: TextShadow.none,
        ),
      ]),
    ]),
    css('#sponsorMe', [
      css('&').styles(
        maxWidth: 500.px,
        padding: Padding.only(left: 48.px, right: 48.px, bottom: 128.px),
        margin: Margin.only(left: Unit.auto, right: Unit.auto),
        textAlign: TextAlign.center,
      ),
      css('.divider').styles(
        width: 200.px,
        height: 1.px,
        margin: Margin.only(left: Unit.auto, right: Unit.auto, bottom: 72.px),
        backgroundColor: const Color.rgba(255, 255, 255, 0.03),
      ),
      css('.avatar').styles(
        width: 72.px,
        height: 72.px,
        margin: Margin.only(left: Unit.auto, right: Unit.auto, bottom: 12.px),
        radius: BorderRadius.circular(36.px),
      ),
      css('.message').styles(
        margin: Margin.only(bottom: 24.px),
        color: const Color.rgba(255, 255, 255, 0.4),
        fontSize: 14.px,
        lineHeight: 1.2.em,
      ),
      css('.sponsor-button', [
        css('&').styles(
          padding: Padding.only(left: 12.px, right: 12.px, top: 4.px, bottom: 4.px),
          radius: BorderRadius.circular(4.px),
          color: Colors.black,
          fontSize: 12.px,
          fontWeight: FontWeight.bold,
          textDecoration: TextDecoration.none,
          textTransform: TextTransform.upperCase,
          backgroundColor: const Color.rgba(255, 255, 255, 0.5),
        ),
        css('i').styles(
          margin: Margin.only(right: 4.px),
        ),
        css('&:hover').styles(
          backgroundColor: Colors.white,
        ),
      ]),
    ]),
    css.media(MediaQuery.all(maxWidth: 599.px), [
      css('header', [
        css('.header-image').styles(
          width: 100.percent,
        ),
        css('.brand-name').styles(
          fontSize: 16.px,
        ),
        css('.podcast-player', [
          css('&').styles(
            margin: Margin.only(left: 16.px, right: 16.px),
          ),
          css('.podcast-player-iframe').styles(
            width: 100.percent,
            height: 224.px,
          ),
        ]),
      ]),
      css('article', [
        css('h2').styles(
          margin: Margin.only(bottom: 12.px),
          fontSize: 28.px,
        ),
        css('h3').styles(
          margin: Margin.only(bottom: 12.px),
          fontSize: 22.px,
        ),
        css('h4').styles(
          margin: Margin.only(bottom: 12.px),
          fontSize: 18.px,
        ),
        css('h5').styles(
          margin: Margin.only(bottom: 12.px),
          fontSize: 16.px,
        ),
        css('h6').styles(
          margin: Margin.only(bottom: 12.px),
          fontSize: 14.px,
        ),
        css('pre[class*=language-]', [
          css('&').styles(
            padding: Padding.all(0.5.em),
            margin: Margin.only(left: Unit.zero, right: Unit.zero),
          ),
          css('> code').styles(
            fontSize: 12.px,
          ),
        ]),
      ]),
    ]),
  ];
}
