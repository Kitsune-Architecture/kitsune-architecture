/// The anchor GitHub gives a heading: the id of a heading the content does
/// not declare, as in the pages written in code. The headings of the
/// content bring theirs from `core/`, computed the same way, so a link that
/// works on GitHub works on the site.
String anchorOf(String heading) {
  var text = heading
      .replaceAllMapped(RegExp(r'!?\[([^\]]*)\]\([^)]*\)'), (m) => m.group(1)!)
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('`', '')
      .replaceAll('*', '')
      .toLowerCase();
  text = text.replaceAll(RegExp(r'[^\p{L}\p{N}\p{M} _-]', unicode: true), '');
  return text.replaceAll(' ', '-');
}
