import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Social links bar displayed in the header and footer.
class SocialBar extends StatelessComponent {
  const SocialBar({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'social',
      [
        a(
          href: 'http://eepurl.com/ibsGtf',
          target: Target.blank,
          [
            i(classes: 'bi bi-envelope-fill', []),
          ],
        ),
        div(classes: 'separator', [const RawText('&nbsp;')]),
        a(
          href: 'https://twitter.com/FlutterBounties',
          target: Target.blank,
          [
            i(classes: 'bi bi-twitter-x', []),
          ],
        ),
        div(classes: 'separator', [const RawText('&nbsp;')]),
        a(
          href: '/rss_feed.xml',
          target: Target.blank,
          [
            i(classes: 'bi bi-rss-fill', []),
          ],
        ),
      ],
    );
  }

  static List<StyleRule> get styles => [
    css('.social', [
      css('&').styles(
        display: Display.inlineFlex,
        margin: Margin.only(left: Unit.auto, right: Unit.auto, bottom: 48.px),
        alignItems: AlignItems.center,
        raw: {'flex-basis': 'auto'},
      ),
      css('i').styles(
        margin: Margin.all(24.px),
        color: const Color('#00B2FF'),
        fontSize: 24.px,
      ),
      css('a:hover i').styles(
        color: const Color('#22DDFF'),
      ),
      css('.separator').styles(
        width: 100.px,
        height: 1.px,
        backgroundColor: const Color('#444444'),
      ),
    ]),
    css.media(MediaQuery.all(maxWidth: 599.px), [
      css('.social', [
        css('i').styles(
          fontSize: 18.px,
        ),
        css('.separator').styles(
          width: 48.px,
        ),
      ]),
    ]),
  ];
}
