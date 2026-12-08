/// The pages of the site that are not in `docs/`: the landing page at `/`
/// and the home of each language. They are written here, and not as files,
/// because they link to the current version, which `versions.yaml` says.
library;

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
];

String _landing(Site site) => '''
# Kitsune Architecture

<div class="choose-language">

[**Español**](es/)

Kitsune es una arquitectura de organización estructural para proyectos de software: define dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con los demás.

[**English**](en/)

Kitsune is a structural organization architecture for software projects: it defines where each element of the system lives, what responsibility it has, and how it relates to the others.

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
  b.writeln('# Kitsune Architecture');
  b.writeln();
  b.writeln(
    es
        ? 'Kitsune es una arquitectura de organización estructural para proyectos de software. Define con precisión dónde vive cada elemento del sistema, qué responsabilidad tiene y cómo se relaciona con los demás, independientemente del lenguaje, framework o tecnología utilizada.'
        : 'Kitsune is a structural organization architecture for software projects. It defines precisely where each element of the system lives, what responsibility it has, and how it relates to the others, independently of the language, framework, or technology used.',
  );
  b.writeln();
  b.writeln(es ? '## La especificación' : '## The specification');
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
    b.writeln(
      es
          ? '- [Versión ${v.version}](${v.path}/index.md), archivada.'
          : '- [Version ${v.version}](${v.path}/index.md), archived.',
    );
  }
  b.writeln();
  b.writeln(
    es ? '## Para llevarla a un proyecto' : '## To bring it into a project',
  );
  b.writeln();
  b.writeln(
    es
        ? '''- [Kitsune para Flutter](implementations/flutter/kitsune-flutter.md): la implementación para Flutter, normativa.
- [Guía de Kitsune para Flutter](implementations/flutter/guide/index.md): paso a paso, construyendo el proyecto de ejemplo.
- [Adoptar Kitsune](guides/adopting-kitsune.md): cómo se lleva Kitsune a un proyecto y cómo se mantiene ahí.
- Migración: [de la 1 a la 2](migration/v1-to-v2.md) y [de la 2.0 a la 2.1](migration/v2.0-to-v2.1.md).'''
        : '''- [Kitsune for Flutter](implementations/flutter/kitsune-flutter.md): the implementation for Flutter, normative.
- [Kitsune for Flutter guide](implementations/flutter/guide/index.md): step by step, building the example project.
- [Adopting Kitsune](guides/adopting-kitsune.md): how Kitsune is brought into a project and how it is kept there.
- Migration: [from 1 to 2](migration/v1-to-v2.md) and [from 2.0 to 2.1](migration/v2.0-to-v2.1.md).''',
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
