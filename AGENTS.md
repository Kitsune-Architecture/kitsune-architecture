# AGENTS.md

This repository is **the specification of Kitsune Architecture**: its source
in Markdown, the site made from it and the checks that keep it consistent.

**To apply Kitsune in another project**, this is not the file: read
[Kitsune with agents](site/content/en/agents/index.md) and copy its
[`AGENTS.md` template](site/content/en/agents/agents-template.md), or install the
[skills](site/skills/). There is also one agent for any technology, only text,
in alpha ([its page](site/content/en/agents/agent/index.md)): it sets up the
whole working folder.

## What is where

| Path | What it is |
|---|---|
| `site/content/es/`, `site/content/en/` | **The source**, inside the site that publishes it. Spanish is the source; English is its translation |
| `site/content/<lang>/spec/` | The current version (see `site/versions.yaml`) |
| `site/content/<lang>/draft/<version>/` | The next version while it is being written, whole, with the same folders inside as the content's root. There is none now |
| `site/content/<lang>/archive/<version>/` | A published version, **frozen** |
| `site/content/<lang>/implementations/screens/` | Kitsune for screens, the recommended form for an interface with screens: with no framework, language or package. The only implementation with pages of its own |
| `site/content/<lang>/tutorials/<technology>/<project>/` | The tutorials, by technology, each one named after the project it builds: `tutorials/flutter/kitsune-task-flow/` builds the example step by step, and its last chapter gathers what Flutter, Dart and its packages add. A technology has no norm and no agent: its tutorial carries its version (`implementations` in `site/versions.yaml`, without `path`) |
| `site/content/<lang>/guides/`, `migration/`, `agents/` | Guides, not normative |
| `site/versions.yaml` | The versions, which one is current, the examples the tutorials take their code from, and where the agent is. The site publishes it, and the agents read it |
| `site/` | The site (Jaspr), which is Kitsune Architecture read from one place: its content is the docs (`site/content/`) |
| `tool/docs_check/` | The checks; CI runs them on every pull request |
| `site/skills/` | Agent skills that point to the docs. The site publishes them, one by one and in a zip: `kitsune`, `kitsune-screens` and `kitsune-setup`, none by technology |

The agent is installed from
[`kitsune-agents`](https://github.com/Kitsune-Architecture/kitsune-agents): one
agent for any technology, only text. Its pages are here, in
`site/content/<lang>/agents/agent/`, and the repository carries a copy of its
method, its setup and its skills, which
`dart run docs_check:agent <clone>` (from `tool/docs_check`) writes from the
site, with its own templates; its tag is `agents` in `agents_repository`
(`site/versions.yaml`). The `versions` check reads the repository, at that tag,
from a clone next to this repository or inside the folder `KITSUNE_EXAMPLES`
names.

## Changing the docs

- **Spanish first, then English.** Every English page carries the
  `source_hash` of the Spanish it translates; when the Spanish changes, update
  the English and its hash
  (`dart run docs_check:source_hash ../../site/content/es/<page>.md`, from
  `tool/docs_check`). Both languages have the same files, the same headings,
  the same code blocks and the same ids.
- **A frozen version never changes.** `MANIFEST.sha256` guards it. A mistake in
  it is fixed in the next version, not there.
- **A new version of an implementation starts with one command**:
  `dart run docs_check:archive <implementation> --next <version>` (from
  `tool/docs_check`; `--spec <version>` if it implements another spec). It
  copies the current version whole (its pages and its tutorials') to `archive/<implementation>/<version>/`, freezes it, lists it
  in `versions.yaml` and raises the version of the current pages. It prints
  what is left by hand. The archived pages are copied as they were: a link
  out of their folder is read from the root, and a link to the spec goes to
  the version the page is written for (`DocsRepo.linkTarget`).
- **Rule ids never change their number.** A rule is defined as
  `<a id="rN"></a>` followed by `### RN · …`, once per version and language. A
  rule that goes away leaves its number unused.
- **Norm or guide.** The specification is normative; a recommended form, like
  Kitsune for screens, is followed, not imposed, and guides are not normative. Something is a **norm** when it holds for every project in
  its scope, ignoring it breaks a principle, there is one correct form and it
  can be checked; it is a **guide** when it is one valid way among several.
- **The tutorials do not copy code.** Their code blocks come from their
  example (`kitsune_task_flow`, `kitsune_task_board`) at the tag
  `versions.yaml` names, through `<!-- include <example>:path#region -->`
  markers. Never edit an
  included block by hand: change the example, move its tag, and run
  `dart run docs_check:includes`. Its comments go in the language of the page:
  their translations are in `site/comments/<language>/<example>.yaml`.
- **An agent never signs off a commit.** `Signed-off-by` certifies the origin of
  the work ([CONTRIBUTING](CONTRIBUTING.md)), and only a person can do it: never
  write it, nor run `git commit -s`. Say that an agent helped with a
  `Co-Authored-By` or `Assisted-by` line.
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

The `includes` check reads the examples (`kitsune_task_flow`,
`kitsune_task_board`) from clones next to this repository or inside the folder `KITSUNE_EXAMPLES` names.

A change is finished when `dart test` passes in `tool/docs_check` and, if it
touches the site, in `site/` too.
