import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// A line of text with `*bold*` and `` `code` `` marks, as its pieces. It
/// goes inside whatever holds text: a `p`, an `li`, a heading.
class RichComponentShared extends StatelessComponent {
  const RichComponentShared(this.text, {super.key});

  final String text;

  static final _marks = RegExp(r'\*([^*]+)\*|`([^`]+)`');

  @override
  Component build(BuildContext context) {
    final pieces = <Component>[];
    var at = 0;
    for (final m in _marks.allMatches(text)) {
      if (m.start > at) pieces.add(.text(text.substring(at, m.start)));
      pieces.add(m[1] != null ? b([.text(m[1]!)]) : code([.text(m[2]!)]));
      at = m.end;
    }
    if (at < text.length) pieces.add(.text(text.substring(at)));
    return .fragment(pieces);
  }
}
