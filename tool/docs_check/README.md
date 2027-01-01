# docs_check

The checks that keep the docs of Kitsune consistent, so they do not have to be
fixed by hand again and again. CI runs them on every pull request.

| Check | What it guarantees |
|---|---|
| `structure` | `site/content/` holds `es` and `en` with **the same files**; every page has a `title`; every translation has a `source_hash` |
| `translations` | A translation is **up to date** with its Spanish source (`source_hash`), has the same headings, code blocks and explicit ids, and no line left in Spanish, nor a word in a tree, a template or a comment of the code |
| `links` | Every relative link, image and anchor **exists** (anchors use GitHub's slugs, which the site uses too) |
| `rules` | Each rule is defined **once** per version and language, with the id `r<n>` before its heading; no gaps in the numbering; every `R<n>` cited exists in the version the page follows |
| `frozen` | A version marked `frozen` in `versions.yaml` **does not change**: its `MANIFEST.sha256` says so |
| `versions` | `versions.yaml` is valid, its folders exist, the READMEs name the current version, and the repository of the agent, at its tag, holds what the site says |
| `private` | Nothing private reaches the public docs, the READMEs or the site (`private.yaml`) |
| `includes` | The code of the guides **is the example's, at its tag**, with its comments in the language of the page, and their screenshots are the example's, byte for byte; the example implements the version `versions.yaml` says |

```sh
cd tool/docs_check
dart test                          # every check on the repo, and proof that each one can fail
dart run docs_check                # the same, as a report
dart run docs_check links rules    # only some checks
dart run docs_check:source_hash ../../site/content/es/<page>.md   # the source_hash of a translation
dart run docs_check:freeze ../../site/content/es/archive/<version>  # freeze a version, once
dart run docs_check:includes      # write the code and the screenshots of the guides from the examples
dart run docs_check:agent <kitsune-agents folder>   # write the method, the setup and the skills into the repository of the agent
dart run docs_check:archive <implementation> --next <version>   # archive the current version of an implementation and start the next one
```

`includes` reads each example of `versions.yaml` from a clone at its tag: next
to this repository (`../kitsune_task_flow`), or inside the folder the
environment variable `KITSUNE_EXAMPLES` names. The repository of the agent is
read in the same way. CI clones them.

## Writing the docs

- **Spanish is the source.** Write or change `site/content/es/…` first; then update
  `site/content/en/…` and set its `source_hash`.
- **A rule** is written as `<a id="r41"></a>` followed by its heading,
  `### R41 · …`. The id is the same in both languages, so a link to `#r41`
  works in both. Rules are never renumbered or removed.
- **Link to a heading of another language** by its own slug: anchors of
  headings change with the language; ids of rules do not.
- **Code from an example is included, never copied.** A line
  `<!-- include kitsune_task_flow:lib/…/file.dart#region -->` goes right above a
  fenced block, and `dart run docs_check:includes` writes the block: the whole
  file, or the lines between `// #region <name>` and `// #endregion <name>`,
  at the tag of the example. To follow a new version of the example, move its
  `tag` in `versions.yaml` and run it again.
- **The comments of that code go in the language of the page.** The example
  keeps its own (`language` in its `kitsune.json`); for a page in another one,
  `site/comments/<language>/<example>.yaml` holds each comment with its
  translation, and `docs_check:includes` writes the block with them. Only the
  comments change, never the code. A comment that is new or changes in the
  example makes the check fail until it is translated, and a translation no
  page shows, until it is deleted.
