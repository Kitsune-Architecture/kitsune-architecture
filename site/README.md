# The site

The Kitsune Architecture site, made with [Jaspr](https://jaspr.site) and
`jaspr_content` from the Markdown in [`content/`](content): the source of the
specification lives here, and the site is where Kitsune is read, in one place.
It follows [Kitsune for screens](content/en/implementations/screens/kitsune-screens.md), written in Jaspr as the
[Jaspr tutorial](content/en/tutorials/jaspr/kitsune-task-board/08-jaspr-and-dart.md) gathers it.
[`kitsune.json`](kitsune.json) says its form, and `dart test` checks the code against it.

It is static: the pages are HTML made at build time. Only the pieces that
respond to the reader are compiled for the browser, as `@client` components:
the search box, the version, language and theme menus, the menu on narrow screens, the table of
contents, the copy buttons, and the board, the levels and the map of the
welcome page. The pages read well without them.

CI publishes it on GitHub Pages from `main`
([`site.yml`](../.github/workflows/site.yml)). On a pull request it is built
and its links are checked, but it is not published.

## What it has

- **Both languages and every version.** The routes mirror `content/`:
  `/es/spec/07-rules/`, `/en/archive/2.0/`. Each page links to the same page
  in the other language, and the version menu goes to the same page in the
  other version. [`versions.yaml`](versions.yaml) says which version is
  current; the others say whether they are archived or in preparation.
- **The same anchors as GitHub.** A heading gets the id `docs_check` gives it
  (`githubSlug`), which comes from `core/` with its page, so a link that works
  on GitHub works on the site, and the `links` check covers both.
- **Light and dark**: the theme of the system, or the one the reader chooses in
  the top bar, which the browser remembers.
- **Search** in the browser, over `<lang>/search.json`: one entry per section,
  in the version being read. `R41` goes straight to the rule. What a search
  finds, and in what order, is a policy of `core/` (`SearchPolicyRule`): the
  search box asks its logic, the logic asks a consumer, and the box only
  marks the words found.
- **For language models:** `llms.txt`, `llms-full.txt` (the current spec in
  English, in one file), the Markdown of every page next to it
  (`/en/spec/07-rules.md`) and `kitsune-rules.md` for each version, with every
  rule taken from where the spec defines it.
- **Downloads**, not versioned in git (R-11): the docs of each language in a
  zip and the current spec in one HTML file, with its images inside.
  [`release-downloads.yml`](../.github/workflows/release-downloads.yml)
  attaches them to each release.

## Build it

The versions are pinned (R-10): Dart 3.13, `jaspr_cli` 0.23.4 and, through
`pubspec.lock`, every package. CI uses the same ones.

The tool that checks the architecture,
[`kitsune_check_dart`](https://github.com/Kitsune-Architecture/kitsune_check_dart),
comes from its repository, at the tag `pubspec.yaml` names, like any other
package.

```sh
cd site
dart pub get
dart pub global activate jaspr_cli 0.23.4
jaspr build                       # the pages, into build/jaspr
dart run tool/after_build.dart    # what is not a page (see lib/interface/shared/outputs/)
dart run tool/check_links.dart    # every link of the site, and its anchor
dart run tool/serve.dart          # http://localhost:8080/
dart run kitsune_check_dart .     # the architecture, against kitsune.json
dart test                         # the architecture, routes, links, rules, the HTML download, search
```

While writing, `jaspr serve` shows a page that changes in `content/` when the
browser reloads, without starting again: the logic of the site subscribes to
the changes, through `core/` (the Jaspr tutorial, *The content*).

Two values say where the site is published. `configs/` reads them as
definitions of compilation, so `jaspr build` and `tool/after_build.dart` take
them with `--dart-define` and `-D`; `tool/check_links.dart` and
`tool/serve.dart`, as environment variables:

| Name | What it is | Default |
|---|---|---|
| `KITSUNE_SITE_BASE` | The path it is served under: `/kitsune-architecture/` on GitHub Pages | `/` |
| `KITSUNE_SITE_URL` | Its full address, for the files read away from the site (`llms.txt`, the downloads, `kitsune-rules.md`) | none: they link to GitHub |

```sh
jaspr build --dart-define=KITSUNE_SITE_BASE=/kitsune-architecture/
dart run -DKITSUNE_SITE_BASE=/kitsune-architecture/ tool/after_build.dart
KITSUNE_SITE_BASE=/kitsune-architecture/ dart run tool/check_links.dart
```

Build, check and serve with the same `KITSUNE_SITE_BASE`. In Git Bash on
Windows, a value that starts with `/` is turned into a Windows path: set it
from PowerShell, or with `MSYS_NO_PATHCONV=1`.

## How it is made

| Folder | What it holds |
|---|---|
| `lib/main.server.dart`, `lib/main.client.dart` | The two entry points: the server loads the docs and builds every page; the browser hydrates the `@client` pieces, under one `ProviderScope` |
| `lib/configs/` | The constants (the repository, the colours by role, the widths where the page changes) and the environment (`KITSUNE_SITE_BASE`, `KITSUNE_SITE_URL`) |
| `lib/core/` | Everything that comes from outside or goes to it, answered with a `ResponseRule`. Four domains: `docs` (`versions.yaml` and every page with its text, read through `docs_check`, and its changes while writing), `build` (what is written into `build/jaspr`), `search` (the index, asked for from the browser, and its policy: what a search finds) and `theme` (the one the reader chose). The only place that touches the disk, the network or the storage of the browser is `infra/` |
| `lib/interface/app/` | The `ContentApp`: its loader, which takes the pages from the site's logic and reads nothing, the extension of the Markdown (ids, links, alerts, colours, the map of chapter 5), its `PageLayout` and the global styles |
| `lib/interface/layouts/docs/` | The layout of every page, with its top bar, its logics (the menu and the search) and its pages: the home of each language and the page of a document |
| `lib/interface/pages/redirect/` | The root of the site and `404.html`: they open the home of the default language, English (`SiteConstantConfig.defaultLanguage`). The top bar changes the language |
| `lib/interface/shared/` | What the interface shares: the logics of the site and of the build, the injections, the components, the helpers, the words, and the files that are not pages (`outputs/`, put together here, and packed and written through `core/` by `tool/after_build.dart`) |
| `kitsune.json` | The form of `interface/`, the layer of each package and the inventory of the data rules, which `kitsune_check_dart` checks |
| `web/` | The icons |

The site has no `<base>` element: it would send the links to `#anchors` to
the root. Every link it writes starts with the base instead.
