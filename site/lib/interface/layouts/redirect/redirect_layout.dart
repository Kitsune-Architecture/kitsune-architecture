/// The page at the root of the site, which has no language of its own: it
/// sends the reader straight to the home of the default language, and the
/// top bar changes the language from there. GitHub Pages also answers a
/// missing page with it (`404.html`), so [to] is a full path, with the base.
library;

import 'dart:convert';

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:kitsune_site/configs/configs.dart';

class RedirectLayout extends StatelessComponent {
  const RedirectLayout({required this.to, super.key});

  /// Where it sends the reader: `/kitsune-architecture/en/`.
  final String to;

  @override
  Component build(BuildContext context) => Document(
    title: 'Kitsune Architecture',
    lang: SiteConstantConfig.defaultLanguage,
    base: null,
    head: [
      link(rel: 'canonical', href: to),
      // `replace`, so that going back does not come here again.
      script(content: 'location.replace(${jsonEncode(to)});'),
      meta(httpEquiv: 'refresh', content: '0; url=$to'),
    ],
    body: p(classes: 'redirect-layout', [
      a(href: to, [.text('Kitsune Architecture')]),
    ]),
  );
}
