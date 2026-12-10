# Record · `<prefix>/<branch-name>`

**Date:** \<YYYY-MM-DD>. **From:** `<repo>` `<integration branch>` `<commit>`. **Plan:** `plans/<file>.md`, **approved with \<what was chosen>**. **Script:** `scripts/script-<repo>-<name>.md`, \<N> steps, **passed by the person**.

> **Template of a record.** It is written **when the branch closes**, when the person says «close the
> branch» and before giving the merge commands (the method, §4, step 8). It is copied to
> `notebook/records/record-<repo>-<name>.md`. This box is deleted.

---

## What was happening

\<The problem or the gap, as it was before the branch.>

## What was decided

- \<Each decision of the plan, with what was chosen and, if they said it, its why in their words.>
- \<What was decided along the way, outside the plan.>

## What was done

| Phase | Repo | Commit | What |
|---|---|---|---|
| F0 | `<repo>` | `<commit>` | \<The decisions written> |
| F1 | `<repo>` | `<commit>` | \<…> |

**Checked:**
- \<Tests: how many, with the architecture ones; the analyzer.>
- \<The app run: what the console said.>
- \<The criteria marked, each with the test and the script step that check it.>
- \<The script, passed by the person, and in how many rounds.>

**README and CHANGELOG**: \<what was updated in each repository the branch touched, or why it wasn't needed (the method, §4, step 8)>.

## What was fixed along the way

- \<What came out different from the plan or what the script uncovered, and how it was fixed.>

## What is left

- \<What wasn't done, with its place: its row, or the document that will build it.>

## The lesson

\<Only one, the one that holds for the branches to come.>
