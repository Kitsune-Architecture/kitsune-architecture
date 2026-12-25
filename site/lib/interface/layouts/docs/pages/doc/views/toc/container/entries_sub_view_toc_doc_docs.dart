import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// A heading of the page in its table of contents.
class EntryTocDocDocs {
  const EntryTocDocDocs({
    required this.id,
    required this.text,
    this.children = const [],
  });

  @decoder
  factory EntryTocDocDocs.fromJson(Map<String, Object?> json) =>
      EntryTocDocDocs(
        id: json['id']! as String,
        text: json['text']! as String,
        children: [
          for (final c in json['children']! as List)
            EntryTocDocDocs.fromJson(c as Map<String, Object?>),
        ],
      );

  final String id;
  final String text;
  final List<EntryTocDocDocs> children;

  @encoder
  Map<String, Object?> toJson() => {
    'id': id,
    'text': text,
    'children': [for (final c in children) c.toJson()],
  };
}

/// The headings of the page, with the section being read marked as the
/// reader scrolls, and kept in sight in a long list (the rules have 49).
@client
class EntriesSubViewTocDocDocs extends StatefulComponent {
  const EntriesSubViewTocDocDocs({
    required this.title,
    required this.entries,
    super.key,
  });

  /// `En esta página`.
  final String title;
  final List<EntryTocDocDocs> entries;

  @override
  State<EntriesSubViewTocDocDocs> createState() =>
      _EntriesSubViewTocDocDocsState();
}

class _EntriesSubViewTocDocDocsState extends State<EntriesSubViewTocDocDocs> {
  static const _headings =
      '.content-component-shared h2[id], .content-component-shared h3[id]';

  String? _current;
  final _visible = <String, bool>{};

  @override
  void initState() {
    super.initState();
    if (!kIsWeb || component.entries.isEmpty) return;
    final observer = web.IntersectionObserver(
      _onIntersect.toJS,
      web.IntersectionObserverInit(rootMargin: '-60px 0px -60% 0px'),
    );
    final headings = web.document.querySelectorAll(_headings);
    for (var i = 0; i < headings.length; i++) {
      observer.observe(headings.item(i)! as web.Element);
    }
  }

  void _onIntersect(
    JSArray<web.IntersectionObserverEntry> entries,
    web.IntersectionObserver _,
  ) {
    for (final e in entries.toDart) {
      _visible[e.target.id] = e.isIntersecting;
    }
    // The first heading in sight, in the order of the page.
    final headings = web.document.querySelectorAll(_headings);
    String? current;
    for (var i = 0; i < headings.length; i++) {
      final id = (headings.item(i)! as web.Element).id;
      if (_visible[id] ?? false) {
        current = id;
        break;
      }
    }
    if (current == null || current == _current) return;
    setState(() => _current = current);
    _keepInSight(current);
  }

  void _keepInSight(String id) {
    final toc =
        web.document.querySelector('.toc-view-doc-docs') as web.HTMLElement?;
    if (toc == null) return;
    // By its attribute: an id can have accents, which a selector would need
    // escaped.
    final links = toc.querySelectorAll('a');
    web.HTMLElement? link;
    for (var i = 0; i < links.length; i++) {
      final a = links.item(i)! as web.HTMLElement;
      if (a.getAttribute('href') == '#$id') link = a;
    }
    if (link == null) return;
    if (link.offsetTop < toc.scrollTop ||
        link.offsetTop > toc.scrollTop + toc.clientHeight - 40) {
      toc.scrollTop = link.offsetTop - toc.clientHeight / 3;
    }
  }

  Iterable<Component> _entriesPartView(List<EntryTocDocDocs> list) sync* {
    for (final e in list) {
      yield li([
        a(href: '#${e.id}', classes: e.id == _current ? 'is-active' : null, [
          .text(e.text),
        ]),
        if (e.children.isNotEmpty) ul([..._entriesPartView(e.children)]),
      ]);
    }
  }

  @override
  Component build(BuildContext context) {
    if (component.entries.isEmpty) {
      return aside(classes: 'toc-view-doc-docs', []);
    }
    return aside(classes: 'toc-view-doc-docs', [
      p(classes: 'toc-view-doc-docs__title', [.text(component.title)]),
      ul([..._entriesPartView(component.entries)]),
    ]);
  }
}
