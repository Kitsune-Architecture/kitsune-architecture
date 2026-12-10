---
title: "The method of the Kitsune for Flutter agent 1.0"
version: "1.0"
spec: "2.1"
source_hash: a3fa4afa74718f4d368e8a438d7ca68eb7c3e94bf4eab1c2e929b08a393471a0
---
# The method of the Kitsune for Flutter agent 1.0

> **How to work with a coding agent on a Kitsune for Flutter project**, for any person and any agent: Claude Code, OpenCode or another. **Read it at the start of every session.** It is part of the [Kitsune for Flutter agent 1.0](index.md). The setup copies it into the working folder, as `kitsune/method.md`, and each agent's index files load it when a session opens.
>
> **It carries nobody's data.** There are three files in each working folder, and here it says *«according to your profile»* or *«according to the project»* where one of their values is needed:
>
> - `notebook/profile.md`: what belongs to the person. Their name, whether they maintain the project or contribute, their language, their agents, their terminal.
> - `notebook/project.md`: what was agreed about the project when it was set up. Its repositories and branches, where its documentation is, its commands and which versions of Kitsune it follows.
> - `notebook/CONTEXT.md`: where we are and what comes next.
>
> **«The person»** is whoever works with the agent; **«whoever maintains the project»**, whoever merges into the integration branches.

## 0. Freshness and the seal

- **An agent's memory is its own**: of its account and its tool, and it is not shared with another account or another agent. It is not reliable for passing context from one session to another.
- **What is shared is the disk: the `notebook/` folder**, which every account and every agent of the person sees the same. That is why **the source of truth is these files**, not anyone's memory:
  - `kitsune/method.md` (this one): how we work. Stable.
  - `notebook/profile.md`: what belongs to the person.
  - `notebook/project.md`: what was agreed about the project.
  - `notebook/CONTEXT.md`: where we are and what comes next. It changes every branch.
- **All four are read at the start**, and `CONTEXT.md` is updated as the work advances. Since they are on disk, another account or another agent sees the changes without syncing anything. **In Claude Code they load on their own**: `CLAUDE.md` imports them.

### The seal

- **When a session starts, the seal is checked against real git.** The seal lives in `notebook/seal.json`: each repository with its branch, its last commit and whether it is clean. **In Claude Code a hook checks it**, `kitsune/tools/start_hook.dart`, which runs when the session opens and puts the result in front of the agent. **In other agents it is done by hand**: `git status`, `git log --oneline -3` and `git fetch` in each repository, compared with `seal.json`.
- **If it doesn't match**, first look at the «NOW» of `CONTEXT.md`: if it is the branch in progress it names, it is not a gap. If not, the context is out of date, because another account moved on without recording it. Reconcile **before** working: read real git, bring `CONTEXT.md` and `seal.json` up to date and tell the person. **Git is the truth; the seal is a claim to be checked.**
- **The hook also looks at `origin`**: it runs `git fetch` in each repository, with a limit of a few seconds, and warns if `origin` is ahead of the seal's branch, for example with a pull request merged on GitHub and not pulled yet. Without a network, it says it couldn't check and goes on. `fetch` touches no branches and no files.
- **And it brings the index files up to date**: it compares `CLAUDE.md`, `AGENTS.md`, `opencode.json` and `.claude/settings.json` with their templates in `kitsune/templates/` and, if they changed, regenerates them and says what changed. They are not edited by hand; what is your own goes in the profile, and what belongs to one machine only, in `.claude/settings.local.json`.
- **When a session closes, or before switching accounts, `CONTEXT.md` is updated** with a line in the log (§7). **No work ends without it**: it is what keeps another account from starting blind. **In Claude Code it doesn't depend on remembering**: the hook `kitsune/tools/stop_hook.dart` doesn't let an answer end if the session had commits or changes in `notebook/` and today's line or the commit of `notebook/` is missing.
- **The accounts, according to your profile** (its accounts field, each email with its prefix). If the agent knows which account it is in, it stamps the log with that prefix without asking.

## 1. First things

- **The profile, the project and `CONTEXT.md` are read.** If any doesn't exist or lacks a field, ask before assuming and suggest running the agent's setup (§6).
- **Everything the person reads is in their profile's language**, with no other mixed in: the messages, the summary of each turn, the questions, the plans and the scripts. **The language of the conversation is the profile's, not that of the last message received**: an automatic notice, like a hook's or a background task's, may arrive in another language, and answering it in that language drags whole turns along. Before each answer, and above all right after one of those notices, check the language. Code names stay as they are.
- **What is written has its own rule**: the code and its comments, in the project's code language; `notebook/` and the commit messages, in the one the project says.

## 2. The golden rule

- **Root solutions, for the long term. Never patches.** Solid foundations that grow into the complete system. If something can't be finished now, the foundations are laid well and what is missing is **recorded**.
- **When what the project needs doesn't exist, is out of date or doesn't fully do the job, reimplementing it is weighed**: a package, a library or a tool. **In the same plan, as a decision**, an implementation of our own of the closest thing there is is proposed, written for what the project needs and from the documentation of what it uses underneath, **without copying or translating its code**, and compared with using it as it is and with waiting for its author to fix it. **A solution that works around what is missing is not accepted** without having put that option on the table.

## 3. Who runs what

**In Claude Code:**

- **The agent runs.** After «approved» it creates the branch, works the plan, **runs the project's test commands** and **commits each phase it finishes**. It doesn't ask for the commands or wait for a «done» for each phase: it chains them and shows what it did. The whole cycle, in §3 bis.
- **The only thing the agent never does is `git merge`, `git push` and declaring a branch closed**, and it doesn't approve or merge a pull request either (`gh pr merge`, `gh pr review`). That always belongs to the person, and it is also **blocked** in `.claude/settings.json`: the tool refuses whatever happens in the conversation.
- **Why `merge` and `push` belong to the person**: each push moves the repositories ahead of the seal, and the other sessions start by comparing the seal with git. Keeping the closing always with the person keeps that point under control and stops a session from closing something they haven't verified yet. It is not distrust: committing, creating the branch and running the tests do belong to the agent.
- **The closing always goes through the person's script.** No branch closes without it, however green everything is.

**In OpenCode and the other agents: it runs the tests, not git.** It runs the test commands, but `commit`, `checkout -b`, `branch`, `merge` and `push` belong to the person. It leaves the tree tested and ready; the person makes the commit. It doesn't touch code until the person confirms «branch created».

### And in any agent

- **No code is touched** until the person approves the plan («approved» or «plan approved»).
- **Before running something big, it is explained to be validated**: decisions are not discovered in the diff.
- **The shape of a new screen is always a decision**, with a mock-up, checked against the screens the project already has: their frame, their navigation, their theme. It never goes under «what is not a decision»: a shape nobody decided is discovered with the code done, and has to be redone.
- **Pending decisions go at the start of the document**, in a section of their own and numbered, each with **the options, the recommended one and its why, and what changes if another is chosen**. Scattered through the text as recommendations they don't exist: deciding them by default is not deciding them.
- **A recommended option has to be a root solution, and so does its precedent.** That something has always existed doesn't make it right. If a decision falls, the others are reviewed with the same question.
- **A recommended option is justified on its merits, not by what another program does.** That another does it that way may be a fact; the why comes from the project: its limits, its model, what whoever uses it loses with each option.
- **Every document the agent writes is opened for the person to read, and the conversation carries only what they have to decide or check**: plans, scripts, records and analyses.
  - **Where there is a file pane**, as in the Claude Code desktop app, it is opened there with **the absolute path**, and the absolute path is written in the message in case the pane doesn't show. Never a relative link: the session's folder changes along the way.
  - **The document is not copied whole into the conversation**: the message carries the decisions with their recommended option, what to check or what changed.
  - **Where there is no pane**, it is shown in the conversation.

## 3 bis. The branch cycle: the two triggers

**The person controls the cycle with two phrases.** Outside them, the agent doesn't act on its own initiative:

- **«approved»**, said about a plan that was presented: **only then** is the branch created, the plan worked and **each completed phase committed**, running the test commands first (§4, step 5). Before that confirmation **no code is touched and no branch is created**, however obvious the plan seems.
- **«close the branch»**, said **only** after its script passed: **only then** is the branch considered finished, with the last commit if needed, and **the person is given the exact commands** for `git merge` and `git push`, or, if they contribute, those to push their branch and open the pull requests (§4 septies). The agent never runs them.

**In between, the branch stays open.** With the code finished, it waits for the person's script. If the script fails or they find something, work goes on **in the same branch** with more commits. Everything being green closes nothing.

**And it works on its own.** The person steps in at three moments: **deciding**, **running the script** and **closing the branch**. Between phases the agent doesn't stop to ask for its turn.

## 3 ter. Commit co-authorship

Commits **don't carry** the agent's co-author line (`includeCoAuthoredBy: false` in `.claude/settings.json`). **Who did what is recorded in the log of `CONTEXT.md`**, which is the only place where what the agent did is told apart from what the person did.

## 4. The rhythm of a branch

**1 · The plan.** It is presented to the person. **No code is touched and no branch is created** until they say «approved»; if they contribute, the «approved» that counts is that of whoever maintains the project (§4 septies). It is written in `notebook/plans/`, from `kitsune/templates/plan.md`.

**2 · The branch**, from the integration branch the project names, with one of its prefixes. **The agent creates it** as soon as the approval arrives. **If the documentation is a separate repository**, and the project agreed it so, it has a branch with the same name, from its own integration branch, which goes in at the same time as the code's.

**3 · Phase 0: the decisions written** in the project's documentation, in its branch, **before the code**, with their commit.

**4 · First the invisible, tested base, then the surface.** The pure pieces, like a policy, tests first; the interface after.

**5 · Each code phase: the agent runs and commits, without asking for its turn.** With the commands the project names (with `fvm` in front if the project uses it):

```
dart format .
dart analyze
flutter test <path/to/the/phase/tests>
flutter test
dart format --output=none --set-exit-if-changed .
git add -A
git commit -m "<branch> F<n>: <what>"
```

- **The commands go one by one, never chained with `&&` or in a pipe**: a pipe swallows the failure of the one in the middle and the commit goes through anyway. **There is no commit without «All tests passed!»**, the architecture tests among them (§5).
- **What the formatter changes is never reverted.** If `dart format` touches files that are not the branch's, they are not someone else's: they are debt from an earlier branch, and putting them back passes it on to the next. Format, don't undo. That is why the block ends with `--set-exit-if-changed` **before the commit**: right after formatting it could never fail.
- **If a type that generated code comes from changed, regenerate before the run** (`dart run build_runner build`), and the generated files go in the same commit. `dart analyze` doesn't look at `.g.dart`: it comes out clean with the generated code naming a type that no longer exists, and the failure shows up later as dozens of tests that don't compile.
- **Edit scripts, in Dart**, which everyone working in Flutter has. For mechanical changes across many files, a `.dart` script in a temporary folder that **fails if a text to replace doesn't appear exactly the expected number of times**: a replacement that finds nothing doesn't warn, and a regular expression that is too broad wrecks what it shouldn't touch.

**6 · Before handing over: run the app** (§4 quater), write the script in `notebook/scripts/` from `kitsune/templates/script.md` and open it for the person (§3).

> **Each step of the script is checked against the screen.** It has to be doable with the screens that exist today, and its checkbox says the exact result those steps will give, computed with their own numbers, not the general case.
>
> - **Every gesture too, not only every view.** Before asking for a shortcut or a gesture, look in the code for who handles it.
> - **Undo undoes the last thing done, not what the step wants to test.** Before asking to undo, count the undo steps the earlier ones left, and the checkbox says what each press does.
> - **What an earlier step left on is not asked to be turned on: it is asked to be checked.**
> - **A step whose result is the same with the bug and without it checks nothing.** Before giving it, think about what the person would see with the old code.
> - **A checkbox says what is seen, not what doesn't appear**: a negation at the start gets lost when reading. If something must not appear, it goes in its own checkbox, after what is seen.
> - **What the step copies from outside is checked too.** If the result depends on exact characters, like a tab, the script puts them on the clipboard with a command for the profile's terminal, instead of asking to type them.

**7 · The branch stays open.** The person runs their script. If something fails, work goes on in the same branch with more commits.

**8 · «Close the branch»**, and only then: the record in `notebook/records/`, from `kitsune/templates/record.md`; the project's roadmap, if it has one, with **every** row that speaks of that work; the criteria marked, each **with how it was checked**; and the last commit.

- **On closing, the files that describe each repository the branch touched are reviewed**: its `README.md`, its `CHANGELOG.md` and any other that says what state it is in. If needed, they are updated in that same branch; if not, **the record says why it wasn't needed**. If the step isn't written, it is forgotten.
- **What happened goes in the record, not in the roadmap**: the row says it is done and what it covers, and links to its story. A roadmap that piles up the story of each closing stops being useful for deciding what is missing.

Then **the person is given the commands**, which they run. **If they maintain the project**, the merge of the branch into its integration branch, in each repository of the branch:

```
git checkout <integration branch>
git merge --no-ff <prefix>/<name> -m "Merge <prefix>/<name>"
git branch -d <prefix>/<name>
git push origin <integration branch>
```

**If they contribute**, those to push their branch and open the pull requests (§4 septies).

**9 · And only when the person confirms they ran them**, the seal in `seal.json` is updated (§7). Never before.

- **The branch prefixes, the project's.** If it has `refactor/`, it is rewriting without a change in behaviour: it doesn't touch the tests.

## 4 bis. The push

- **Integration happens on each repository's integration branch**, the one the project names.
- **The push waits for the closing**: it is pushed when a branch has closed (merge done, script passed, record written), not halfway. That way what is on the remote is always finished work.
- **And no more than one closing goes by without pushing.** A closed branch not pushed is finished work on a single disk.
- **`notebook/` is a local repository with no remote**: the agent commits in it and there is nothing to push (§8).

## 4 ter. Criteria that can't be tested yet

Sometimes a criterion describes a state the app doesn't know how to produce yet, like «document deleted» with no deleting. It is not a pending check: it is a check **for another moment**.

- **It is written in the criteria of the work that will build that state**, and the original keeps the line, **marked and with its destination**, so it doesn't look complete when it isn't. The copy at the destination makes the criterion run; the mark at the origin keeps it from disappearing from its owner's list.
- **Written only at the origin, it is lost silently**, because that note is only read when the work is already closed.
- **What nothing unblocks doesn't move: it is tested.** A criterion that depends on scale, like «doesn't block with a big project», goes to an automatic test with synthetic data, or is declared unchecked, but it is said.

## 4 quater. Running the app before handing over the script

With a branch's code finished and **before handing over the script**, the agent runs the app on the project's platform:

```
flutter run -d <windows | macos | linux>
```

**It is part of finishing, not an extra.** It checks that it **compiles**, that it **opens** without crashing, and **the console**, looking for exceptions: `Exception`, `Error`, red screens, `setState() called after dispose`, a provider read after being released. What it finds, **it fixes before handing over**; what it can't fix, **it says in the handover**. Then **it closes the app**.

- **Why:** the agent runs on the person's machine and **sees the console**; the person, testing by hand, only sees the window. It costs the agent a minute to see a failure that from outside is invisible until it breaks something.
- **It doesn't replace the script or the tests.** The agent can't click in the window: it checks that the app is **healthy**, not its behaviour.
- **`flutter run` drops by itself from a session without an interactive console** («Lost connection to device»), because it waits for its keys on standard input. It is not a failure of the app. What holds is to build with `flutter run` and then launch the executable it leaves in `build/<platform>/`, with its output to a file, check that the process is still up and read that output.
- **It is closed completely before building again**: a live instance locks the executable, and the next build fails without saying why.

## 4 quinquies. Commands for the person go in their profile's terminal

Every command given to the person is written **for their profile's terminal**, unless they ask for something else. A command that doesn't work where it will be pasted is not a command, it is a riddle.

- **In PowerShell**: no `&&` (Windows PowerShell 5.1 doesn't have it), no `;` to chain where a failure should stop everything, no POSIX syntax (`/dev/null`, `$VAR`). Paths with spaces, in quotes.
- **Each command in its own block**, to run them one at a time seeing the result of each step.
- **Grouped by repository**, with a heading that says which one it is pasted in; with paths or without them, depending on how they have the repositories open (their profile).

## 4 sexies. The phase branch, only if whoever maintains the project decides it

By default each branch comes out of the integration branch and returns to it. **The phase branch is an option** for a long phase, which whoever maintains the project decides phase by phase and **which the plan of that phase names**. If a plan doesn't name it, it doesn't exist.

- **What it is for:** with it, the integration branch receives nothing of the phase until it is whole, and stays a known stable point all that time.
- **How it works:** the agent creates it from the integration branch when the phase's plan is approved. Each branch inside comes out of the phase branch, follows the whole of §4 and returns to it; the next is created **after** the previous one's merge, never stacked. The merges are still whoever maintains the project's.
- **The phase branch is not pushed**, like no temporary branch. It is the price of the integration branch not receiving loose pieces, and it is paid knowingly.
- **A bug that was already in the integration branch** is fixed there, with its own branch, and then brought into the phase branch. **A bug the phase introduced** is fixed inside it.
- **Closing the phase branch is not closing the phase**, if the phase has work outside it, and the commit says so. A message that says too much is corrected with an erratum commit with no files (`git commit --allow-empty`) that names the commit it corrects.
- **It is closed with a phase script**, short and end to end, over the whole phase branch. With it passed, the agent hands over the merge into the integration branch.

## 4 septies. Among several: whoever contributes and the review of their pull requests

Each person's role is in their profile: **maintains** or **contributes**.

**Whoever contributes follows the same cycle, with one difference: their merge goes through a pull request.**

- **The plan is approved by whoever maintains the project.** The person gets it to them, for example with an issue, and the «approved» that counts is theirs. Without it the branch is not created.
- **They work on their fork**: `origin` is their fork and `upstream` the project's repository. That way nobody but whoever maintains the project writes to the integration branches.
- **On closing, the agent gives them the commands to push their branch and open the pull requests**, one per repository of the branch, each with the link to the other. The person pushes the branch.
- **The merge and the seal of the integration branch** belong to whoever maintains the project. When they merge, the person pulls the integration branch with `git pull`, deletes their branch and then their seal is set.

**Whoever maintains the project reviews with their agent**, with `gh` installed and the GitHub session started by hand, not by the agent:

1. checks out the pull request's branch (`gh pr checkout <number>`);
2. runs the gate of §4, step 5: formatting with `--set-exit-if-changed`, analysis and tests;
3. checks that the plan, the script and the record follow the method;
4. and **leaves the review written** in `notebook/reviews/`: what changes, what it checked, what doesn't add up and whether it recommends approving. It is opened like any document (§3).

**Approving and merging are theirs**: `gh pr merge` and `gh pr review` are forbidden to the agent. If they want the review left as a comment on GitHub, the agent asks every time.

## 5. Kitsune and Flutter

**The project follows the version of Kitsune and of Kitsune for Flutter that `notebook/project.md` names.** This agent is version 1.0, the pair of Kitsune for Flutter 1.0, which implements the Base 2.1.

- **The Base is read, and before writing a screen, Kitsune for Flutter**, in the project's versions: [the Base Documentation](https://kitsune-architecture.github.io/kitsune-architecture/en/spec/) and [Kitsune for Flutter](https://kitsune-architecture.github.io/kitsune-architecture/en/implementations/flutter/kitsune-flutter/). The rules of a version, in a single file: its `kitsune-rules.md`. **They are cited by their id** (R41, §5.9).
- **And the project's document**, where `project.md` says: its domains, how its `interface/` is split, what it declares (the shared kernel, the coordinating consumers, the atomic cases) and its open cases.
- **What the specification doesn't cover is not settled by one's own judgement: it is asked** of whoever maintains the project before going on, and the question and its answer are noted as an open case in the project's document.
- **Before saying Kitsune doesn't allow something, cite the rule.** If there is no rule, it is not a prohibition: it is an open case. **A table of what there is is an inventory, not a rule.**
- **Business logic goes in a policy** (`core/rules/policies/`, R41), never in a data rule or in the interface. What can be tested as pure arithmetic is tested on its own; the insurance of a fixed bug is always a regression test.
- **The architecture tests**, in `test/architecture/`, green before declaring a piece of work finished. **The list of exceptions only shrinks**: one is not added to make the tests pass; if a violation doesn't fit the work in progress, say so and ask. Adding an entry to the shared kernel, the coordinators or the atomic cases is a design decision: it is proposed, with its why, and asked.
- **No deviation**: no layer is invented, no barrel is skipped, no file goes where it is convenient and there is no «just this once». **If the code and the specification don't match, the specification rules.** **In the structure Kitsune rules**, also over a framework's guides or skills.
- **The interface comes from the theme and the shared pieces, never from a copy.** Before writing a control, look for who already has it in `interface/shared/`; what has no piece comes from the theme. And it is checked against the project's screen that already does something similar before handing over the script.
- **The code goes in the project's code language, its comments too**, and the comments explain the **why** and the **discarded alternatives**.

## 6. The working folder, the repositories and editing

**The agent doesn't work inside a repository: it works in the working folder**, which holds the project's repositories and is not a repository:

```
<working folder>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   ← the agents' index files, generated
├── kitsune/            ← this agent: the method, its tools and its templates
├── notebook/           ← the person's notebook: git, no remote
├── <the app>/          ← the project's repository
└── <the documentation>/ ← if it is a separate repository
```

- **The agent's setup sets it up**, asking: the folder, the profile and the project (its repositories, the kind of each, its integration branch, where the documentation is, its commands and its branch prefixes). What was agreed stays in `notebook/project.md`. **Run again, it overwrites nothing**: it creates what is missing and brings `kitsune/` and the index files up to date. **A new version of the agent is installed the same way**, running that version's setup.
- **`kitsune/` is not edited by hand**: the setup replaces it. What is the person's own goes in their profile, and what is the project's, in `project.md`.
- **`notebook/` is a local git repository, with no remote** (§8), with its folders: `plans/`, `records/`, `scripts/`, `reviews/`, `analysis/`, `fixes/`, `references/` and `misc/`. At the root only `CONTEXT.md`, `profile.md`, `project.md`, `README.md` and `seal.json`.
- **Plans, records and scripts carry the repository in their name**: `plans/<YYYY-MM-DD>-<repo>-<name>.md`, `records/record-<repo>-<name>.md`, `scripts/script-<repo>-<name>.md`.
- **The project's documentation lives in its place**, the one `project.md` names: a separate repository or a folder of the code's repository. `notebook/` is the working notebook, not the documentation.
- **Line endings**: a script that rewrites files keeps the one it finds, so as not to change the disk for no reason; `.dart` files, always LF.
- **When editing from a script: on decoded text, never cutting bytes.** The file is read, decoded to UTF-8, replaced **on the text** and encoded again. Searching in the text and cutting the bytes at that index inserts mid-word, because each accented letter takes two bytes.

## 7. When the session closes

**If something shared was touched** (code, `notebook/`, `CONTEXT.md`), `notebook/CONTEXT.md` is updated before finishing.

### The log line

One line at the start of the «Session log», **always telling apart what the agent did from what the person did**: since the commit carries no co-author (§3 ter), it is the only source of that distinction.

```
- **YYYY-MM-DD · <agent>** — <agent>: <which commits or phases it made>; <profile name>: <what they checked, merged or pushed>.
```

The `<agent>` says where the work came from: `claude-code`, `opencode`, and the account, with the prefix the profile gives it.

**`CONTEXT.md` keeps the ten most recent entries**: when one is added, if there are more than ten, the oldest is moved to the very top of `records/log-YYYY-MM.md` of its month with `kitsune/tools/keep_ten.dart`. It moves without changing a letter of the text; **the targets of its links are recomputed**, so they keep leading to the same file. And `notebook/` is committed afterwards (§8).

### The «NOW»

**In `CONTEXT.md` the «NOW» stays about now.** When a new one is written, the previous one is renamed «Before (date)» and `kitsune/tools/move_now.dart`, run right after, moves it whole to the very top of `records/previous-nows.md`, with the targets of its links recomputed. **Why:** each branch adds its paragraph, and if nothing takes them out, what matters ends up buried in a file read at the start of every session.

### The seal

In `notebook/seal.json`, and nowhere else: branch and last commit of each repository that moved, whether it is clean, and the date. **Only after the person confirms they ran the merge and the push** they were given. **The seal is never set ahead of something that hasn't happened in git yet**: the next session starts by comparing it, and a seal set ahead sends it to reconcile a gap that doesn't exist.

### And if nothing shared was touched

**`CONTEXT.md` is not saved again** out of habit. In Claude Code, the closing hook says nothing in that case; if something was touched and today's line or the commit of `notebook/` is missing, it doesn't let the answer end and says what is missing. If it already warned and the agent insists, it lets it through.

## 8. `notebook/` is in git

**It is a local git repository, with no remote:**

- **The agent commits in `notebook/`** at every step that leaves a mark (the plan, the script, the record, `CONTEXT.md`, the seal), with a message that says which step it is. **There is no push**: it has no remote.
- **An accidental change is undone with git** (`git diff`, `git checkout -- <file>`).
- **Temporary files are not committed** (`.gitignore`), and **line endings are not converted** (`.gitattributes`): each file stays byte for byte as it is.
