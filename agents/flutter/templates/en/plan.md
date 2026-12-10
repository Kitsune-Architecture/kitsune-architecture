# Plan · `<prefix>/<branch-name>`

**Date:** \<YYYY-MM-DD> · **From:** `<repo>` `<integration branch>` `<commit>` (and, if there are twin branches, `<docs repo>` `<branch>` `<commit>`). **Row:** \<the roadmap row it builds, if the project has one>. **Asked for by** \<who and when, in their words if there are any>.

> **Status: ⏳ WAITING FOR APPROVAL** — \<N> decisions, below.

> **Template of a branch plan.** It is copied to `notebook/plans/<YYYY-MM-DD>-<repo>-<name>.md`. **No
> code is touched and no branch is created until the person says «approved»** (the method, §3 bis;
> if they contribute, that of whoever maintains the project, §4 septies). The decisions go numbered,
> at the start, each with its options, the recommended one, its why and what changes if another is
> chosen; root solutions, on their merits (the method, §3). Once approved, the status becomes
> «✅ APPROVED by \<who approves> on \<date>, with \<A in all | what was chosen>». This box is deleted.

## What there is today, checked against the code

\<What was measured, not what is assumed: files, counts, what each document says and whether the code follows it. The Kitsune rules that apply, by their id.>

## Decisions

### 1 · \<Is it needed? — the first, if the plan builds something a document takes for granted>

- **A (recommended): \<the option>.**
  - **Why.** \<Its merits in this project, not what another program does.>
  - **What it costs.** \<If it costs something.>
- **B: \<the other>.** \<What changes if it is chosen.>

### 2 · \<Question>

- **A (recommended): \<…>.**
  - **Why.** \<…>
- **B: \<…>.** \<What changes.>

## What is not a decision

- **The branches**: `<prefix>/<name>` in `<repo>`, from `<integration branch>` \<and its twin in the documentation, if there is one>.
- \<What is done without choosing: what follows from a written rule or the only reasonable option.>
- **Checking**: \<which tests, which architecture tests, what is looked at when the app runs>.
- **The script**: \<what it will be about>.

## Phases *(if A in all)*

- **F0 · the decisions written** in the project's documentation: \<which documents and sections>.
- **F1 · \<the pure base, tests first>.**
- **F2 · \<the surface>.**
- **F\<N> · check, run the app and the script.**
