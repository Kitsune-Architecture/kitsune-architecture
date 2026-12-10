# `notebook/`

The working notebook of whoever works on the project: their plans, records, scripts and more.
**It is a local git repository, with no remote**: it has history and a change is undone with git,
but it is not pushed anywhere. It is not part of any of the project's repositories, so nothing
written here dirties their commits. It was set up by the setup of the Kitsune for Flutter agent.

Five files live at the **root**:

| File | What it is |
|---|---|
| `CONTEXT.md` | The «read me first»: the «NOW», the log (the last ten) and what comes next |
| `profile.md` | What belongs to whoever works here: their name, role, language, accounts, agents, terminal |
| `project.md` | What was agreed about the project: its repositories and branches, its documentation, its commands |
| `seal.json` | Branch and last commit of each repository, compared with real git at the start |
| `README.md` | This one |

**The method is not here**: it is in `kitsune/method.md`, and the setup keeps it up to date.

Everything else goes in a folder:

| Folder | What it keeps |
|---|---|
| `plans/` | One plan per branch, before it runs: `YYYY-MM-DD-<repo>-<name>.md`, from `kitsune/templates/plan.md` |
| `records/` | What was done in each branch: `record-<repo>-<name>.md`, from `kitsune/templates/record.md`. And the history of `CONTEXT.md`: each month's log (`log-YYYY-MM.md`) and the previous «NOW»s (`previous-nows.md`) |
| `scripts/` | The script of each branch: `script-<repo>-<name>.md`, from `kitsune/templates/script.md` |
| `reviews/` | Reviews of other people's pull requests, if you maintain the project |
| `analysis/` | Long reasoning and audits |
| `fixes/` | Defects found and how they were fixed |
| `references/` | Reference material of your own |
| `misc/` | Everything else. Deletable |

**Rule:** nothing loose at the root except those five; each new file goes into its folder.

**What doesn't go here:** the project's documentation, which lives where `project.md` says, and the
method, in `kitsune/`.
