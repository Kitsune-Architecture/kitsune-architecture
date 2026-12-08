# The site

The Kitsune Architecture site, made with [Jaspr](https://jaspr.site) and
`jaspr_content` from the Markdown in [`../docs`](../docs). It is static: the
pages are HTML made at build time, and the browser runs no Dart, only
[`web/site.js`](web/site.js), a short script for the search box, the menu on
narrow screens, the copy buttons and the table of contents. The pages work
without it.

CI publishes it on GitHub Pages from `main`
([`site.yml`](../.github/workflows/site.yml)). On a pull request it is built
and its links are checked, but it is not published.

## What it has

- **Both languages and every version.** The routes mirror `docs/`:
  `/es/spec/07-rules/`, `/en/archive/2.0/`. Each page links to the same page
  in the other language, and the version menu goes to the same page in the
  other version. [`versions.yaml`](../versions.yaml) says which version is
  current; the others say whether they are archived or in preparation.
- **The same anchors as GitHub.** A heading gets the id `docs_check` gives it
  (`githubSlug`), so a link that works on GitHub works on the site, and the
  `links` check covers both.
- **Search** in the browser, over `<lang>/search.json`: one entry per section,
  in the version being read. `R41` goes straight to the rule.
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

```sh
cd site
dart pub get
dart pub global activate jaspr_cli 0.23.4
jaspr build                       # the pages, into build/jaspr
dart run tool/after_build.dart    # what is not a page (see lib/src/outputs.dart)
dart run tool/check_links.dart    # every link of the site, and its anchor
dart run tool/serve.dart          # http://localhost:8080/
dart test                         # routes, links, rules, the HTML download, search
```

Two environment variables say where the site is published:

| Variable | What it is | Default |
|---|---|---|
| `KITSUNE_SITE_BASE` | The path it is served under: `/kitsune-architecture/` on GitHub Pages | `/` |
| `KITSUNE_SITE_URL` | Its full address, for the files read away from the site (`llms.txt`, the downloads, `kitsune-rules.md`) | none: they link to GitHub |

Build, check and serve with the same `KITSUNE_SITE_BASE`. In Git Bash on
Windows, a value that starts with `/` is turned into a Windows path: set it
from PowerShell, or with `MSYS_NO_PATHCONV=1`.

## How it is made

| File | What it does |
|---|---|
| `lib/main.server.dart` | The app: loads `docs/` and the home pages, with the site's extension and layout |
| `lib/src/site.dart` | What the site knows about the docs: pages, routes, versions, the sidebar, the words of its interface |
| `lib/src/loader.dart` | Loads `docs/`; gives a route ending in a dot (`2.0`) an `index.html`, so `jaspr build` writes a folder |
| `lib/src/extensions.dart` | Heading ids, links and images with the base, alert titles in the page's language, Dart code coloured |
| `lib/src/layout.dart` | The one layout: top bar, sidebar, page, table of contents |
| `lib/src/home.dart` | The landing page and the home of each language |
| `lib/src/outputs.dart` | The files that are not pages, written by `tool/after_build.dart` |
| `web/` | The styles, the script and the icons |

The site has no `<base>` element: it would send the links to `#anchors` to
the root. Every link it writes starts with the base instead.
