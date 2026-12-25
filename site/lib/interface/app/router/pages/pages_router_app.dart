/// The pages of the site that are not in the content: the root, which only
/// opens the default language (`RedirectPage`), and the home of each
/// language. They are written here, and not as files, because they link to
/// the current version, which `versions.yaml` says.
library;

import 'package:jaspr_content/jaspr_content.dart';

import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:kitsune_site/core/core.dart';

List<MemoryPage> homePagesRouterApp(SiteLogicShared site) => [
  MemoryPage(
    path: 'index.md',
    initialData: {
      'page': {'title': 'Kitsune Architecture'},
    },
    content: '',
  ),
  for (final lang in site.languages)
    MemoryPage(
      path: '$lang/index.md',
      initialData: {
        'page': {'title': 'Kitsune Architecture', 'home': true},
      },
      content: _home(site, lang),
    ),
  // A version written only in Spanish says so in the other language, where
  // its pages would be.
  for (final lang in site.languages)
    for (final v in site.specs)
      if (!v.isIn(lang))
        MemoryPage(
          path: '$lang/${v.path}/index.md',
          initialData: {
            'page': {'title': 'Kitsune Architecture ${v.version}'},
          },
          content: _onlyInSpanish(site, v),
        ),
];

/// The page of [v] in a language it was not written in. Spanish is the
/// source, so it is the language such a version is in, and English, the
/// other language of the site, is the one this page is written in.
String _onlyInSpanish(SiteLogicShared site, SpecDocsDataRule v) {
  // From `en/archive/1.0/` up to `en/`, and up to the content.
  final up = List.filled(v.path.split('/').length, '..').join('/');
  return '''
# Kitsune Architecture ${v.version}

> [!NOTE]
>
> Version ${v.version} was written only in Spanish, before the documentation had translations. It is kept as it was, as a record of where Kitsune comes from, and it is not translated.

- [Read version ${v.version} in Spanish]($up/../es/${v.path}/index.md).
- [Go to the current version, ${site.current.version}]($up/${site.current.path}/index.md).
''';
}

String _home(SiteLogicShared site, String lang) {
  final es = lang == 'es';
  final current = site.current;
  final drafts = [
    for (final v in site.specs)
      if (site.statusOf(v) == 'draft') v,
  ];
  final archived = [
    for (final v in site.specs)
      if (site.statusOf(v) == 'archived') v,
  ];
  final b = StringBuffer();
  // The welcome (`WelcomeViewHomeDocs`) has the title and tells what Kitsune is;
  // this Markdown is its footer (`HomeFooterViewHomeDocs`), one column per heading.
  b.writeln(es ? '## Las versiones' : '## The versions');
  b.writeln();
  b.writeln(
    es
        ? '- [Versión ${current.version}](${current.path}/index.md), la actual.'
        : '- [Version ${current.version}](${current.path}/index.md), the current one.',
  );
  for (final v in drafts) {
    // A version that is not in this language links to the page that says so.
    final link = v.isIn(lang) ? '${v.path}/index.md' : '${v.path}/';
    final spanishOnly = !v.isIn('en');
    b.writeln(
      es
          ? '- [Versión ${v.version}]($link), en preparación${spanishOnly ? ', solo en español' : ''}.'
          : '- [Version ${v.version}]($link), in preparation${spanishOnly ? ', in Spanish only' : ''}.',
    );
  }
  for (final v in archived) {
    // A version that is not in this language links to the page that says so.
    final link = v.isIn(lang) ? '${v.path}/index.md' : '${v.path}/';
    final spanishOnly = !v.isIn('en');
    b.writeln(
      es
          ? '- [Versión ${v.version}]($link), archivada${spanishOnly ? ', solo en español' : ''}.'
          : '- [Version ${v.version}]($link), archived${spanishOnly ? ', in Spanish only' : ''}.',
    );
  }
  b.writeln();
  b.writeln(
    es ? '## Para llevarla a un proyecto' : '## To bring it into a project',
  );
  b.writeln();
  // One line per implementation with pages of its own, as `versions.yaml`
  // lists them, by the title of its entry page; then the tutorials, by
  // technology.
  for (final i in site.docs.implementations) {
    final path = i.path;
    if (path == null) continue;
    final entry = site.page(lang, '$path/index.md');
    if (entry == null) continue;
    b.writeln(
      es
          ? '- [${entry.title}]($path/index.md): la forma recomendada, sobre la Base ${i.spec}.'
          : '- [${entry.title}]($path/index.md): the recommended form, on the Base ${i.spec}.',
    );
  }
  for (final i in site.docs.implementations) {
    final name = SiteLogicShared.technologyName(i.name);
    for (final t in i.tutorials) {
      if (site.page(lang, '${t.path}/index.md') == null) continue;
      b.writeln(
        es
            ? '- En $name, el tutorial [${t.name}](${t.path}/index.md) y su ejemplo: cómo se aplica, paso a paso.'
            : '- In $name, the tutorial [${t.name}](${t.path}/index.md) and its example: how it is applied, step by step.',
      );
    }
  }
  b.writeln(
    es
        ? '- Migración a la 3.0: [desde la 2.0](migration/v2.0-to-v3.0.md) y [desde la 1.0](migration/v1.0-to-v3.0.md).'
        : '- Migration to 3.0: [from 2.0](migration/v2.0-to-v3.0.md) and [from 1.0](migration/v1.0-to-v3.0.md).',
  );
  b.writeln();
  b.writeln(es ? '## Descargas' : '## Downloads');
  b.writeln();
  b.writeln(
    es
        ? '''- [La especificación ${current.version} en un solo HTML](../downloads/kitsune-spec-es.html), para leerla sin conexión.
- [Toda la documentación en Markdown](../downloads/kitsune-docs-es.zip), con sus imágenes.'''
        : '''- [The ${current.version} specification in a single HTML file](../downloads/kitsune-spec-en.html), to read it offline.
- [All the documentation in Markdown](../downloads/kitsune-docs-en.zip), with its images.''',
  );
  b.writeln();
  b.writeln(es ? '## Para agentes' : '## For agents');
  b.writeln();
  b.writeln(
    es
        ? '''- [Kitsune con agentes](agents/index.md): qué leen, qué se les pide y cómo se comprueba lo que hacen, con [la plantilla de `AGENTS.md`](agents/agents-template.md).
- [`llms.txt`](../llms.txt): el índice de la documentación en Markdown, para modelos de lenguaje.
- [`kitsune-rules.md`](${current.path}/kitsune-rules.md): las reglas de la versión ${current.version} en un solo archivo, generado a partir de su definición.'''
        : '''- [Kitsune with agents](agents/index.md): what they read, what is asked of them and how what they do is checked, with [the `AGENTS.md` template](agents/agents-template.md).
- [`llms.txt`](../llms.txt): the index of the documentation in Markdown, for language models.
- [`kitsune-rules.md`](${current.path}/kitsune-rules.md): the rules of version ${current.version} in a single file, generated from their definition.''',
  );
  return b.toString();
}
