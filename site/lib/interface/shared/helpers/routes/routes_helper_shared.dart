/// Route of a Markdown file inside the content of [lang], without the base:
/// a file is a folder, and an index is its folder.
///
/// `spec/07-rules.md` → `/es/spec/07-rules/`; `spec/index.md` → `/es/spec/`.
String routeOf(String lang, String path) {
  var r = path.substring(0, path.length - '.md'.length);
  if (r == 'index') {
    r = '';
  } else if (r.endsWith('/index')) {
    r = r.substring(0, r.length - 'index'.length);
  } else {
    r = '$r/';
  }
  return '/$lang/$r';
}
