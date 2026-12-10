# AGENTS.md

This repository is **the specification of Kitsune Architecture**: its source
in Markdown, the site made from it and the checks that keep it consistent.

**To apply Kitsune in another project**, this is not the file: read
[Kitsune with agents](docs/en/agents/index.md) and copy its
[`AGENTS.md` template](docs/en/agents/agents-template.md), or install the
[skills](skills/). In a Flutter project, the
[agent for Flutter](docs/en/agents/flutter/index.md)
sets up the whole working folder.

## What is where

| Path | What it is |
|---|---|
| `docs/es/`, `docs/en/` | **The source.** Spanish is the source; English is its translation |
| `docs/<lang>/spec/` | The version being written (see `versions.yaml`) |
| `docs/<lang>/archive/<version>/` | A published version, **frozen** |
| `docs/<lang>/implementations/flutter/` | Kitsune for Flutter (normative), with its entry page and a short page on its agent |
| `docs/<lang>/tutorials/flutter/` | The Kitsune for Flutter tutorial: step by step, building the example. It goes in pair with Kitsune for Flutter (`tutorial` in `versions.yaml`) |
| `docs/<lang>/guides/`, `migration/`, `agents/` | Guides, not normative |
| `versions.yaml` | The versions, which one is current, and the example the guides take code from |
| `site/` | The site (Jaspr), made from `docs/` |
| `tool/docs_check/` | The checks; CI runs them on every pull request |
| `skills/` | Agent skills, one per technology, that point to the docs |
| `agents/flutter/` | The Kitsune for Flutter agent: its setup, tools and templates. Its `VERSION` goes in pair with Kitsune for Flutter's (`versions.yaml`); its pages are in `docs/<lang>/agents/flutter/`, with a short one in `implementations/flutter/with-an-agent.md` |

## Changing the docs

- **Spanish first, then English.** Every English page carries the
  `source_hash` of the Spanish it translates; when the Spanish changes, update
  the English and its hash
  (`dart run docs_check:source_hash ../../docs/es/<page>.md`, from
  `tool/docs_check`). Both languages have the same files, the same headings,
  the same code blocks and the same ids.
- **A frozen version never changes.** `MANIFEST.sha256` guards it. A mistake in
  it is fixed in the next version, not there.
- **Rule ids never change their number.** A rule is defined as
  `<a id="rN"></a>` followed by `### RN · …`, once per version and language. A
  rule that goes away leaves its number unused.
- **Norm or guide.** The specification and the implementations are normative;
  guides are not. Something is a **norm** when it holds for every project in
  its scope, ignoring it breaks a principle, there is one correct form and it
  can be checked; it is a **guide** when it is one valid way among several.
- **The Flutter tutorial does not copy code.** Its code blocks come from
  `kitsune_task_flow` at the tag `versions.yaml` names, through
  `<!-- include kitsune_task_flow:path#region -->` markers. Never edit an
  included block by hand: change the example, move its tag, and run
  `dart run docs_check:includes`.
- **Generated files are not edited**: `kitsune-rules.md`, `llms.txt`, the search
  index and the downloads come out of the site build (`site/tool/after_build.dart`).
- **Nothing private.** No names of private projects or people and no dated
  decisions (*"decided by … on …"*): the docs say what the rule is, not who
  decided it when. The `private` check enforces it.
- **The content of the specification is not decided here.** What it does not
  cover is asked of the maintainer, and a change to it goes through an issue
  with the organisation's *Spec change* template. Before saying the
  specification does not allow something, cite the rule.

## Commands

```sh
cd tool/docs_check
dart test                      # every check, and proof that each one can fail
dart run docs_check            # the same, as a report

cd site                        # the site: see site/README.md
dart test
jaspr build && dart run tool/after_build.dart && dart run tool/check_links.dart
```

The `includes` check reads `kitsune_task_flow` from a clone next to this
repository or inside the folder `KITSUNE_EXAMPLES` names.

A change is finished when `dart test` passes in `tool/docs_check` and, if it
touches the site, in `site/` too.
