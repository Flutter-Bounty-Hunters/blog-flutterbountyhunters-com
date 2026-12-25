import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'social_bar.dart';

/// Shared page footer containing the [SocialBar].
class BlogFooter extends StatelessComponent {
  const BlogFooter({super.key});

  @override
  Component build(BuildContext context) {
    return footer([
      const SocialBar(),
    ]);
  }

  static List<StyleRule> get styles => [
    ...SocialBar.styles,
    css('footer').styles(
      padding: Padding.only(top: 96.px, bottom: 96.px),
      textAlign: TextAlign.center,
    ),
  ];
}
