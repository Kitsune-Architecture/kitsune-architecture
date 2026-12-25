import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:path/path.dart' as p;

/// Over a page of a version that is not the current one: which it is, and
/// the way to the same page in the current one. A version of the spec, or
/// an earlier version of an implementation. And over the pages of Kitsune
/// with agents while it is in alpha.
class BannerViewDocDocs extends StatelessComponent {
  const BannerViewDocDocs({
    required this.site,
    required this.lang,
    required this.path,
    this.version,
    super.key,
  });

  final SiteLogicShared site;
  final String lang;
  final String path;

  /// The version of the spec the page is in, if it is in one.
  final SpecDocsDataRule? version;

  @override
  Component build(BuildContext context) {
    final t = texts[lang]!;
    if (site.archivedOf(path) case (final old, final now)) {
      // The same page in the current version, or its index.
      final rel = p.posix.relative(path, from: old.archivedIn);
      final target =
          site.page(lang, rel) ?? site.page(lang, '${now.path}/index.md');
      final text = t['archivedEditionBanner']!
          .replaceAll('{t}', SiteLogicShared.technologyName(now.name))
          .replaceAll('{v}', old.version)
          .replaceAll('{c}', now.version);
      return div(classes: 'banner-view-doc-docs is-archived', [
        span([.text(text)]),
        if (target != null)
          a(href: site.url(site.routeOfPage(target)), [
            .text(t['goToCurrent']!),
          ]),
      ]);
    }
    if (site.draftOf(path) case (final draft, final now)) {
      // Written for the draft of the spec, while the current one stands.
      // What is being read: its pages, its agent or one of its tutorials.
      final (here, there) = site.draftFolderOf(path, draft, now);
      final target = there == null ? null : site.page(lang, '$there/index.md');
      // Its name as its index says it, with its version: «Kitsune para
      // pantallas 1.0», «kitsune_task_flow 1.0».
      final name =
          site.page(lang, '$here/index.md')?.title ??
          '${SiteLogicShared.technologyName(now.name)} ${draft.version}';
      final text = [
        t['draftEditionBanner']!
            .replaceAll('{t}', name)
            .replaceAll('{s}', draft.spec)
            .replaceAll('{c}', now.spec),
        // Kitsune with agents in alpha says so on each of its pages.
        if (draft.stage == 'alpha') t['alphaStage']!,
      ].join(' ');
      return div(classes: 'banner-view-doc-docs is-draft', [
        span([.text(text)]),
        if (target != null)
          a(href: site.url(site.routeOfPage(target)), [
            .text(t['goToCurrent']!),
          ]),
      ]);
    }
    if (site.draftSpecOf(path) case final draft?) {
      // A guide or a migration guide written for the draft of the spec: the
      // same page in the current version, if it has one, or its spec.
      final rel = p.posix.relative(
        path,
        from: SiteLogicShared.draftRootOf(draft),
      );
      final now = site.current;
      final target =
          site.page(lang, rel) ?? site.page(lang, '${now.path}/index.md');
      final text = t['draftPageBanner']!
          .replaceAll('{s}', draft.version)
          .replaceAll('{c}', now.version);
      return div(classes: 'banner-view-doc-docs is-draft', [
        span([.text(text)]),
        if (target != null)
          a(href: site.url(site.routeOfPage(target)), [
            .text(t['goToCurrent']!),
          ]),
      ]);
    }
    if (site.alphaOf(path) case final agents?) {
      final name = site.page(lang, '${agents.path}/index.md')?.title;
      return div(classes: 'banner-view-doc-docs is-draft', [
        span([
          .text(t['alphaBanner']!.replaceAll('{t}', name ?? agents.version)),
        ]),
      ]);
    }
    final version = this.version;
    if (version == null) return .empty();
    final status = site.statusOf(version);
    if (status == 'current') return .empty();
    final current = site.current;
    final target = site.sameInVersion(lang, path, current);
    final text = t[status == 'draft' ? 'draftBanner' : 'archivedBanner']!
        .replaceAll('{v}', version.version)
        .replaceAll('{c}', current.version);
    return div(classes: 'banner-view-doc-docs is-$status', [
      span([.text(text)]),
      if (target != null)
        a(href: site.url(site.routeOfPage(target)), [.text(t['goToCurrent']!)]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.banner-view-doc-docs').styles(
      raw: {
        'display': 'flex',
        'flex-wrap': 'wrap',
        'gap': '0.5rem 1rem',
        'align-items': 'center',
        'justify-content': 'space-between',
        'margin-bottom': '1.5rem',
        'padding': '0.75rem 1rem',
        'border-radius': '8px',
        'border': '1px solid ${StylesConstantConfig.line}',
        'background': StylesConstantConfig.bgSoft,
        'font-size': '0.9rem',
      },
    ),
    css('.banner-view-doc-docs.is-archived')
        .styles(raw: {'border-color': StylesConstantConfig.warning}),
    css('.banner-view-doc-docs.is-draft')
        .styles(raw: {'border-color': StylesConstantConfig.note}),
    css.media(MediaQuery.raw('print'), [
      css('.banner-view-doc-docs').styles(raw: {'display': 'none'}),
    ]),
  ];
}
