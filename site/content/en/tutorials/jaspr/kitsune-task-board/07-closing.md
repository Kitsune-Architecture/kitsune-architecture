---
source_hash: 7f1be310bb04ee99caf1eb8abb1ad2b594ba9f4115c90cf60cc6e855bf9f0234
title: "Closing"
version: "1.0"
spec: "3.0"
---
# 6 · Closing

**The site is finished**: a home page and one page per project, generated from their files, with a filter and a search that respond in the browser. What is left is publishing it, and going over what was built.

## 6.1 Publishing under a path

GitHub Pages serves a site under the name of its repository: `/kitsune_task_board/`, not `/`. **Everything that points inside the site has to carry that base in front**: the links, the browser's script and the search index. `BOARD_BASE` gives it, and the same one is used in the three steps. **When compiling and when writing the index it is a compilation definition**, because `configs/` reads it, and does not know who runs it; when serving, a variable, because the tool is outside `lib/`:

```sh
jaspr build --dart-define=BOARD_BASE=/kitsune_task_board/
dart run -DBOARD_BASE=/kitsune_task_board/ tool/after_build.dart
BOARD_BASE=/kitsune_task_board/ dart run tool/serve.dart
```

Three details make it possible, and all three were already seen:

- **No `<base>` in the document**: it would send the links to an `#anchor` to the root.
- **The browser's script is declared by the application**, with the base in front. Jaspr would write it from the root of the domain, so the startup file does not give it `clientId`.
- **The routes do not end in `/`, and the addresses do**: the router does not accept the final slash, and each static page is the folder of its `index.html`. A helper, `urlOf`, goes from one to the other.

## 6.2 What was built

| Layer | What it has | Environment |
|---|---|---|
| `configs/` | The constants of the site and the styles; the environment | Both; the environment, generation |
| `core/rules/` | Data rules, policies, contracts, consumers and the response | Both, without knowing it |
| `core/uses/` | Services, origins and adapters | Both; each service, the environment of its `infra/` |
| `core/infra/` | The files (`@Import.onServer`), the network and the record | Each one, its own |
| `interface/app/` | The document, the router and the global styles | Generation |
| `interface/layouts/` | The frame, its pages, its views and the logic of the search | Generation; the `@client` pieces, also the browser |
| `interface/shared/` | Injections, logics, components, helpers, texts and outputs | Depending on who uses it |

## 6.3 A list to review yours

- [ ] **Each import goes in by the barrel it must**: that of the highest container that holds what is imported and does not hold whoever imports. No exception by environment.
- [ ] **Everything compiles in both environments**: what only exists while generating is imported with `@Import.onServer`, and what only exists in the browser, with `@Import.onWeb`.
- [ ] **The browser instantiates nothing of generation**: its injections only name pieces that work in the browser.
- [ ] **A page that needs data waits for a logic**, never for a consumer or the source.
- [ ] **On a failure while generating, the logic decides by the type**: a declared notice or stopping the build. Never an empty page without saying why.
- [ ] **`@client` only on the highest interactive piece**, and what it gets is simple types or a type of `interface/` with its `@encoder` and its `@decoder`. Never a data rule.
- [ ] **The state of a single piece lives in its `State`**; the one that crosses pieces, in a logic.
- [ ] **What is written while generating goes through `core/`**: the interface builds the output and a consumer writes it.
- [ ] **The styles hang from the class of their piece**, and the shared values are constants by their role.
- [ ] **The architecture tests can fail**: break the code on purpose and watch them fail.

## 6.4 What comes next

What a Kitsune project in Jaspr has to comply with is in [Kitsune for screens](../../../implementations/screens/kitsune-screens.md), and what is the same in any interface, in the [Base documentation](../../../spec/index.md). A case neither of them covers is an **open case** ([§1.4.1](../../../spec/01-introduction.md#141-a-case-the-base-does-not-cover)): it is solved without contradicting any rule and is declared in `kitsune.json`.
