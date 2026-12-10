/// The pages of the site that are not in `docs/`: the landing page at `/`
/// and the home of each language. They are written here, and not as files,
/// because they link to the current version, which `versions.yaml` says.
library;

import 'package:docs_check/docs_check.dart' show SpecVersion;
import 'package:jaspr_content/jaspr_content.dart';

import 'site.dart';

List<MemoryPage> homePages(Site site) => [
  MemoryPage(
    path: 'index.md',
    initialData: {
      'page': {'title': 'Kitsune Architecture', 'home': true},
    },
    content: _landing(site),
  ),
  for (final lang in Site.languages)
    MemoryPage(
      path: '$lang/index.md',
      initialData: {
        'page': {'title': 'Kitsune Architecture', 'home': true},
      },
      content: _home(site, lang),
    ),
  // A version written only in Spanish says so in the other language, where
  // its pages would be.
  for (final lang in Site.languages)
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
String _onlyInSpanish(Site site, SpecVersion v) {
  // From `en/archive/1.0/` up to `en/`, and up to `docs/`.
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

String _landing(Site site) => '''
# Kitsune Architecture

<div class="choose-language">

[**Español**](es/)

Una forma de ordenar un proyecto de software para que siga siendo fácil de entender cuando crece.

[**English**](en/)

A way of organizing a software project so that it stays easy to understand as it grows.

</div>
''';

String _home(Site site, String lang) {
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
  // The welcome (welcome.dart) has the title and tells what Kitsune is;
  // this Markdown is its footer (layout.dart), one column per heading.
  b.writeln(es ? '## Las versiones' : '## The versions');
  b.writeln();
  b.writeln(
    es
        ? '- [Versión ${current.version}](${current.path}/index.md), la actual.'
        : '- [Version ${current.version}](${current.path}/index.md), the current one.',
  );
  for (final v in drafts) {
    b.writeln(
      es
          ? '- [Versión ${v.version}](${v.path}/index.md), en preparación.'
          : '- [Version ${v.version}](${v.path}/index.md), in preparation.',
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
  b.writeln(
    es
        ? '''- [Kitsune para Flutter 1.0](implementations/flutter/kitsune-flutter.md): la implementación para Flutter, normativa, sobre la Base 2.1.
- Migración a la 2.1: [desde la 1.0](migration/v1.0-to-v2.1.md) y [desde la 2.0](migration/v2.0-to-v2.1.md).'''
        : '''- [Kitsune for Flutter 1.0](implementations/flutter/kitsune-flutter.md): the implementation for Flutter, normative, on the Base 2.1.
- Migration to 2.1: [from 1.0](migration/v1.0-to-v2.1.md) and [from 2.0](migration/v2.0-to-v2.1.md).''',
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
