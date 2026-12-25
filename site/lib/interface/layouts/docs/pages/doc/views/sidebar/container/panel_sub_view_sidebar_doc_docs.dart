import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';
import 'package:kitsune_site/interface/layouts/docs/logic/logic_docs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:universal_web/web.dart' as web;

/// An entry of the sidebar.
class LinkSidebarDocDocs {
  const LinkSidebarDocDocs({
    required this.label,
    required this.href,
    required this.active,
  });

  @decoder
  factory LinkSidebarDocDocs.fromJson(Map<String, Object?> json) =>
      LinkSidebarDocDocs(
        label: json['label']! as String,
        href: json['href']! as String,
        active: json['active']! as bool,
      );

  final String label;
  final String href;

  /// The page being read.
  final bool active;

  @encoder
  Map<String, Object?> toJson() => {
    'label': label,
    'href': href,
    'active': active,
  };
}

/// A group of the sidebar: its title, and its entries, under a subtitle
/// each part when it has parts (the tutorials, by technology).
class GroupSidebarDocDocs {
  const GroupSidebarDocDocs({
    required this.title,
    required this.subtitles,
    required this.parts,
  });

  @decoder
  factory GroupSidebarDocDocs.fromJson(Map<String, Object?> json) =>
      GroupSidebarDocDocs(
        title: json['title']! as String,
        subtitles: [for (final s in json['subtitles']! as List) s as String?],
        parts: [
          for (final part in json['parts']! as List)
            [
              for (final l in part as List)
                LinkSidebarDocDocs.fromJson(l as Map<String, Object?>),
            ],
        ],
      );

  final String title;

  /// One per part; `null` when the group is a single list.
  final List<String?> subtitles;
  final List<List<LinkSidebarDocDocs>> parts;

  @encoder
  Map<String, Object?> toJson() => {
    'title': title,
    'subtitles': subtitles,
    'parts': [
      for (final part in parts) [for (final l in part) l.toJson()],
    ],
  };
}

/// The sidebar itself: on a narrow screen it opens from the button of the
/// top bar, and closes when the reader clicks out of it.
@client
class PanelSubViewSidebarDocDocs extends StatefulComponent {
  const PanelSubViewSidebarDocDocs({required this.groups, super.key});

  final List<GroupSidebarDocDocs> groups;

  @override
  State<PanelSubViewSidebarDocDocs> createState() =>
      _PanelSubViewSidebarDocDocsState();
}

class _PanelSubViewSidebarDocDocsState
    extends State<PanelSubViewSidebarDocDocs> {
  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    web.EventStreamProviders.clickEvent.forTarget(web.document).listen((e) {
      if (!context.read(menuLogicDocsProvider)) return;
      if (isInsideEvent(e, '#sidebar') ||
          isInsideEvent(e, '.menu-sub-view-top-bar-docs')) {
        return;
      }
      context.read(menuLogicDocsProvider.notifier).close();
    });
  }

  Component _listPartView(List<LinkSidebarDocDocs> links) => ul([
    for (final l in links)
      li([
        a(
          href: l.href,
          classes: l.active ? 'is-active' : null,
          attributes: {if (l.active) 'aria-current': 'page'},
          [.text(l.label)],
        ),
      ]),
  ]);

  @override
  Component build(BuildContext context) {
    final open = context.watch(menuLogicDocsProvider);
    return nav(
      id: 'sidebar',
      classes: 'sidebar-view-doc-docs${open ? ' is-open' : ''}',
      [
        for (final g in component.groups)
          div(classes: 'sidebar-view-doc-docs__group', [
            p(classes: 'sidebar-view-doc-docs__title', [.text(g.title)]),
            for (final (i, links) in g.parts.indexed) ...[
              if (g.subtitles[i] case final subtitle?)
                p(classes: 'sidebar-view-doc-docs__subtitle', [
                  .text(subtitle),
                ]),
              _listPartView(links),
            ],
          ]),
      ],
    );
  }
}
