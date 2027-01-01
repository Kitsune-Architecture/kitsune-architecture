import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_content/jaspr_content.dart' show TableOfContents;
import 'package:kitsune_site/core/core.dart';
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/views_doc_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';

/// A page of the documentation: the sidebar of its version, its Markdown
/// with the way to the page before and after, and its table of contents.
class DocPageDocs extends StatelessComponent {
  const DocPageDocs({
    required this.site,
    required this.lang,
    required this.path,
    required this.child,
    this.doc,
    this.toc,
    super.key,
  });

  final SiteLogicShared site;
  final String lang;
  final String path;

  /// Its Markdown; `null` for a page the site writes (a version not written
  /// in this language).
  final PageDocsDataRule? doc;

  /// Its headings, as `jaspr_content` collects them.
  final TableOfContents? toc;

  /// Its Markdown, rendered.
  final Component child;

  @override
  Component build(BuildContext context) {
    final doc = this.doc;
    final version = doc == null ? null : site.versionOf(path);
    final nav = site.navOf(lang, site.shownOf(doc, path), at: path);
    return .fragment([
      if (nav.isNotEmpty) SidebarViewDocDocs(site: site, groups: nav, doc: doc),
      main_(id: 'content', [
        if (version != null ||
            site.archivedOf(path) != null ||
            site.draftOf(path) != null ||
            site.draftSpecOf(path) != null ||
            site.alphaOf(path) != null)
          BannerViewDocDocs(
            site: site,
            lang: lang,
            path: path,
            version: version,
          ),
        ContentComponentShared(child: child),
        if (doc != null) PagerViewDocDocs(site: site, groups: nav, doc: doc),
        FooterComponentShared(
          license: texts[lang]!['license']!,
          edit: doc == null ? null : site.githubOf(doc),
          editLabel: texts[lang]!['editOnGitHub'],
        ),
      ]),
      TocViewDocDocs(lang: lang, toc: toc),
    ]);
  }
}
