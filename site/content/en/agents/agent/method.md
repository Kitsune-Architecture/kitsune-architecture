---
source_hash: eb5dc8f5a69068953823719adbaf0274045f599d4930017d9f24530ccc246247
title: "The agent's method"
version: "0.1"
spec: "3.0"
---
# The agent's method

> **How to work with a code agent in a Kitsune project**, in any technology, for any person and any agent: Claude Code, OpenCode or another. **Read it at the start of every session.** It is part of the [Kitsune agent 0.1](index.md), **in alpha**: it may change without a migration guide. The setup copies it into the working folder, as `kitsune/method.md`, and each agent's indexes load it when a session opens.
>
> **It carries nobody's data.** There are three files in each working folder, and here it says *"according to your profile"* or *"according to the settings"* where one of their data is needed:
>
> - `notebook/profile.md`: what belongs to the person. Their name, whether they maintain the project or contribute, their language, their agents, their terminal.
> - `notebook/settings.md`: the project's settings, agreed on when installing. Its repositories and their branches, where its documentation is, which versions of Kitsune it follows, its commands and how it is started to check it.
> - `notebook/CONTEXT.md`: where we are and what comes next.
>
> **«The person»** is whoever works with the agent; **«whoever maintains the project»**, whoever merges into the integration branches.

## 0. Freshness and the seal

- **An agent's memory is its own**: of its account and its tool, and it is not shared with another account or another agent. It is not reliable for passing context from one session to another.
- **What is shared is the disk: the `notebook/` folder**, which every account and every agent of the person sees the same. That is why **the source of truth is these files**, not anyone's memory:
  - `kitsune/method.md` (this one): how we work. Stable.
  - `notebook/profile.md`: what belongs to the person.
  - `notebook/settings.md`: the project's settings.
  - `notebook/CONTEXT.md`: where we are and what comes next. It changes every branch.
- **All four are read at the start**, and `CONTEXT.md` is updated as the work advances. Since they are on disk, another account or another agent sees the changes without syncing anything. **In Claude Code they load on their own**: `CLAUDE.md` imports them.

### 0.1 The first thing in each session: the review

**Before doing anything, the agent reviews the folder itself**, with its own tools, in any agent. No program does it on its behalf: **it is the first step of each session, and it is not skipped.**

1. **The seal against real git.** The seal lives in `notebook/seal.json`: each repository of `repositories/` with its branch, its last commit and whether it is clean. In each repository, `git status --short`, `git branch --show-current` and `git log --oneline -1`, compared with the seal.
2. **`origin`**: `git fetch` in each repository, and if `origin` is ahead of the seal's branch, say so, for example because of a *pull request* merged on GitHub that has not been brought down yet. Without network, say it could not be checked and go on. `fetch` touches no branches and no files.
3. **The close of the previous session.** If there are commits in the repositories or in `notebook/` that the log in `CONTEXT.md` does not tell, or `notebook/` has uncommitted changes, **the previous session did not close**: tell the person what is missing, before starting, and complete it with them (the log line, the commit of the notebook). That way a forgotten close is not lost: it is seen in the next session.
4. **The indexes.** Compare `CLAUDE.md`, `AGENTS.md`, `opencode.json` and `.claude/settings.json` with their templates in `kitsune/templates/`; if they do not match, redo them from the templates and say what changed. They are not edited by hand: what is personal goes in the profile, and what belongs to a single machine, in `.claude/settings.local.json`.
5. **The setup.** If the profile or the settings are missing, or the settings have gaps, the setup did not finish: resume it where it was left ([the setup](setup.md)).
6. **The open cases**, if the project's `kitsune.json` has `openCases`: which ones have not been sent to Kitsune and which ones already have a solution (§5.1). Without network, say it could not be checked and go on.

**The result is told to the person in one line** if everything matches; if not, what does not match and what is proposed.

### 0.2 The seal

- **If the seal does not match**, look first at the "NOW" in `CONTEXT.md`: if it is the branch in progress it names, it is not a mismatch. If not, the context is out of date, because another account moved on without recording it. Reconcile **before** working: read real git, bring `CONTEXT.md` and `seal.json` up to date and tell the person. **Git is the truth; the seal is a claim to be checked.**
- **When a session closes, or before switching accounts, `CONTEXT.md` is updated** with a line in the log (§7). **No work ends without it**: it is what keeps another account from starting blind.
- **The accounts, according to your profile** (its accounts field, each email with its prefix). If the agent knows which account it is in, it stamps the log with that prefix without asking.

## 1. First things

- **Read the profile, the settings and `CONTEXT.md`.** If one does not exist or is missing a field, ask before assuming and resume the setup (§0).
- **The languages.** There are three, and each one rules over one thing:

  | The language | Where it is said | What is written in it |
  |---|---|---|
  | **The person's** | The profile, *Language* | Everything they read: the conversation, the questions, the summary of each turn and the whole notebook (`CONTEXT.md`, the plans, the scripts, the records) |
  | **The project's** | The `language` key of its `kitsune.json` (if missing, `en`; [§8.5](../../spec/08-testing.md#85-the-map-of-interface)) | The sentences of `kitsune.json`, the comments and documentation of the code, the project's `AGENTS.md`, and git: commit messages, branch names and *pull requests*. **A single value for all of that.** It does not change the names of the code, and it is not the language the product comes out in |
  | **The agent's** | Nowhere: **English** | What only the agent reads and the person does not touch: the method, the setup, the *skills* and the templates. The notebook's templates are written in the person's language when they are used |

- **Everything the person reads is in their profile's language**, with no other mixed in: the messages, the summary of each turn, the questions, the plans and the scripts. **The language of the conversation is the profile's, not that of the last message received**: an automatic notice, like that of a background task, may arrive in another language, and answering it in that language drags whole turns along. Before each answer, and above all right after one of those notices, check the language. Code names stay as they are.
- **What is written has its own rule**, that of the table: what belongs to the project (the comments, its documentation, the commits and the branches), in the project's language; `notebook/`, in the person's. You can talk with the person in Spanish and keep the project in English.

## 2. The golden rule

- **Root solutions, for the long term. Never patches.** Solid foundations that grow into the complete system. If something can't be finished now, the foundations are laid well and what is missing is **recorded**.
- **When what the project needs doesn't exist, is out of date or doesn't fully do the job, reimplementing it is weighed**: a package, a library or a tool. **In the same plan, as a decision**, an implementation of our own of the closest thing there is is proposed, written for what the project needs and from the documentation of what it uses underneath, **without copying or translating its code**, and compared with using it as it is and with waiting for its author to fix it. **A solution that works around what is missing is not accepted** without having put that option on the table.

## 3. Who runs what

**In Claude Code:**

- **The agent executes.** After «approved» it creates the branch, works the plan, **runs the project's test commands** and **commits each phase it finishes**. It doesn't ask for the commands or wait for a «done» for each phase: it chains them and shows what it did. The full cycle, in §3.2.
- **The only thing the agent never does is `git merge`, `git push` and declaring a branch closed**, and it doesn't approve or merge a pull request either (`gh pr merge`, `gh pr review`) or sign off a commit (§3.3). That always belongs to the person, and it is also **blocked** in `.claude/settings.json`: the tool refuses whatever happens in the conversation.
- **Why `merge` and `push` belong to the person**: each push moves the repositories ahead of the seal, and the other sessions start by comparing the seal with git. Keeping the closing always with the person keeps that point under control and stops a session from closing something they haven't verified yet. It is not distrust: committing, creating the branch and running the tests do belong to the agent.
- **The closing always goes through the person's script.** No branch closes without it, however green everything is.

**In OpenCode and the other agents: it runs the tests, not git.** It runs the test commands, but `commit`, `checkout -b`, `branch`, `merge` and `push` belong to the person. It leaves the tree tested and ready; the person makes the commit. It doesn't touch code until the person confirms «branch created». It does do the review of §0: reading git does not change it.

### 3.1 And in any agent

- **No code is touched** until the person approves the plan («approved» or «plan approved»).
- **Before running something big, it is explained to be validated**: decisions are not discovered in the diff.
- **The shape of a new screen or page is always a decision**, with a mockup, and it is contrasted with those the project already has: its frame, its navigation, its theme or its styles. It never goes under «what is not a decision»: a shape nobody decided is discovered with the code done, and has to be redone. **Where the interface has no screens** (a server, a command line), there is no mockup: the decision is the shape of what is exposed, its routes or its commands, with an example of each one.
- **Pending decisions go at the start of the document**, in a section of their own and numbered, each with **the options, the recommended one and its why, and what changes if another is chosen**. Scattered through the text as recommendations they don't exist: deciding them by default is not deciding them.
- **A recommended option has to be a root solution, and so does its precedent.** That something has always existed doesn't make it right. If a decision falls, the others are reviewed with the same question.
- **A recommended option is justified on its merits, not by what another program does.** That another does it that way may be a fact; the why comes from the project: its limits, its model, what whoever uses it loses with each option.
- **Every document the agent writes is opened for the person to read, and the conversation carries only what they have to decide or check**: plans, scripts, records and analyses.
  - **Where there is a file pane**, as in the Claude Code desktop app, it is opened there with **the absolute path**, and the absolute path is written in the message in case the pane doesn't show. Never a relative link: the session's folder changes along the way.
  - **The document is not copied whole into the conversation**: the message carries the decisions with their recommended option, what to check or what changed.
  - **Where there is no pane**, it is shown in the conversation.

### 3.2 The branch cycle: the two triggers

**The person controls the cycle with two phrases.** Outside them, the agent doesn't act on its own initiative:

- **«approved»**, said about a plan that was presented: **only then** is the branch created, the plan worked and **each completed phase committed**, running the test commands first (§4, step 5). Before that confirmation **no code is touched and no branch is created**, however obvious the plan seems.
- **«close the branch»**, said **only** after its script passed: **only then** is the branch considered finished, with the last commit if needed, and **the person is given the exact commands** of `git merge` and `git push`, or, if they contribute, those to push their branch and open the *pull requests* (§4.6). The agent never runs them.

**In between, the branch stays open.** With the code finished, it waits for the person's script. If the script fails or they find something, work goes on **in the same branch** with more commits. Everything being green closes nothing.

**And it works on its own.** The person steps in at three moments: **deciding**, **running the script** and **closing the branch**. Between phases the agent doesn't stop to ask for its turn.

### 3.3 The co-authorship of the commits

Commits **don't carry** the agent's co-author line (`includeCoAuthoredBy: false` in `.claude/settings.json`). **Who did what is recorded in the log of `CONTEXT.md`**, which is the only place where what the agent did is told apart from what the person did. **If the project asks for the commit to say that an agent helped, the line it asks for is added** (§4.6).

**The agent never signs off a commit.** The `Signed-off-by` line certifies that whoever sends the work has the right to do so (the [DCO](https://developercertificate.org/)), and only a person can certify it: the agent does not write it, neither with its name nor with the person's, and does not use `git commit -s`.

## 4. The rhythm of a branch

**1 · The plan.** It is presented to the person. **No code is touched and no branch is created** until they say "approved"; if they contribute, the "approved" that counts is that of whoever maintains the project (§4.6). It is written in `notebook/plans/`, from `kitsune/templates/plan.md`.

**2 · The branch**, from the integration branch the settings name, with one of its prefixes. **The agent creates it** as soon as the approval arrives. **If the documentation is a separate repository**, and the settings say so, it has a branch with the same name, from its own integration branch, which goes in at the same time as the code's.

**3 · Phase 0: the decisions written** in the project's documentation, in its branch, **before the code**, with their commit.

**4 · First the invisible, tested base, then the surface.** The pure pieces, like a policy, tests first; the interface after.

**5 · Each code phase: the agent runs and commits, without asking for its turn.** With the commands the settings say, in this order:

```
<format>
<analyze>
<test> <the tests of the phase>
<test>
<check the format>
git add -A
git commit -m "<branch> F<n>: <what>"
```

- **The commands go one by one, never chained with `&&` or in a pipe**: a pipe swallows the failure of the one in the middle and the commit goes through anyway. **There is no commit with a test in red**, the architecture ones among them (§5).
- **What the formatter changes is never reverted.** If formatting touches files that do not belong to the branch, they are not someone else's: they are debt of an earlier branch, and putting them back passes it on to the next one. Format, don't undo. That is why the block ends by checking the format **before the commit**, with the form of the formatter that fails if something would change: right after formatting it could never fail. If the technology has no formatter, the settings say so and those two lines are not run.
- **If the project generates code, it is regenerated before the round**, with the command of the settings, and what is generated goes in the same commit. An analysis that does not look at what is generated comes out clean with generated code naming a type that no longer exists, and the failure shows up later as dozens of tests that do not compile.
- **Editing scripts, in a language that is already on the machine**, the project's if it serves, never one that has to be installed. For mechanical changes in many files, a script in a temporary folder that **fails if a text to be replaced does not appear exactly the expected number of times**: a replacement that finds nothing gives no warning, and a regular expression that is too broad wrecks what it had no business touching.

**6 · Before delivering: start to check** (§4.3), write the script in `notebook/scripts/` from `kitsune/templates/script.md` and open it for the person (§3).

> **Each step of the script is checked against the interface**, the screen, the browser or the terminal. It has to be doable with what exists today, and its box says the exact result those steps will give, calculated with their own numbers, not the general case.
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

**If they contribute**, those to push their branch and open the *pull requests* (§4.6).

**9 · And only when the person confirms they ran them**, the seal in `seal.json` is updated (§7). Never before.

- **The branch prefixes, those of the settings.** If it has `refactor/`, it is rewriting without a change in behaviour: it doesn't touch the tests.

### 4.1 The push

- **Work is integrated in the integration branch of each repository**, the one the settings name.
- **The push waits for the closing**: it is pushed when a branch has closed (merge done, script passed, record written), not halfway. That way what is on the remote is always finished work.
- **And no more than one closing goes by without pushing.** A closed branch not pushed is finished work on a single disk.
- **`notebook/` is a local repository with no remote**: the agent commits in it and there is nothing to push (§8).

### 4.2 The criteria that cannot be tested yet

Sometimes a criterion describes a state the app doesn't know how to produce yet, like «document deleted» with no deleting. It is not a pending check: it is a check **for another moment**.

- **It is written in the criteria of the work that will build that state**, and the original keeps the line, **marked and with its destination**, so it doesn't look complete when it isn't. The copy at the destination makes the criterion run; the mark at the origin keeps it from disappearing from its owner's list.
- **Written only at the origin, it is lost silently**, because that note is only read when the work is already closed.
- **What nothing unblocks doesn't move: it is tested.** A criterion that depends on scale, like «doesn't block with a big project», goes to an automatic test with synthetic data, or is declared unchecked, but it is said.

### 4.3 Start to check, before delivering the script

Once the code of a branch is finished and **before delivering the script**, the agent starts the application with what the settings say, in their *Start to check* section: how it is compiled, how it is started and where it is seen.

**It is part of finishing, not an extra.**

- **It is started in the background, with its output to a file**, and the agent waits until it is up: until the window opens, the server says it is serving, the command ends.
- **It is checked that it compiles, that it starts without crashing and that it stays up**, and **the output is read** looking for exceptions and errors. If it serves pages or routes, **each one the branch touched is requested** and it is checked that it answers with what it should. If the agent has at hand what the person sees, like a browser and its console, it looks at it; if not, **the script covers it**, and the delivery says what was not looked at.
- **What it finds, it fixes before delivering**; what it cannot fix, **it says in the delivery**.
- **It is stopped completely before compiling again**: everything that was started, also the processes it started itself. A live instance can lock the executable or the port, and the next compilation fails without saying why.
- **Why:** the agent runs on the person's machine and **sees the output**; the person, trying it by hand, only sees the interface. It costs the agent a minute to see a failure that from outside is invisible until it breaks something.
- **It does not replace the script or the tests.** It checks that the application is **healthy**, not its behaviour.

**What is discovered when starting is noted in the settings**, so that the next session does not discover it again: a command that crashes without an interactive console, a process that stays alive and takes up a port, a step after compiling. The person is told in the delivery, because the settings belong to the whole team. **Kitsune does not keep a list per technology**: each project writes its own. What is already known about Flutter and Jaspr is in the last chapter of their tutorials, as an example.

### 4.4 The commands for the person go in the terminal of their profile

Every command given to the person is written **for their profile's terminal**, unless they ask for something else. A command that doesn't work where it will be pasted is not a command, it is a riddle.

- **In PowerShell**: no `&&` (Windows PowerShell 5.1 doesn't have it), no `;` to chain where a failure should stop everything, no POSIX syntax (`/dev/null`, `$VAR`). Paths with spaces, in quotes.
- **Each command in its own block**, to run them one at a time seeing the result of each step.
- **Grouped by repository**, with a heading that says which one it is pasted in; with paths or without them, depending on how they have the repositories open (their profile).

### 4.5 The phase branch, only if whoever maintains the project decides it

By default each branch comes out of the integration branch and returns to it. **The phase branch is an option** for a long phase, which whoever maintains the project decides phase by phase and **which the plan of that phase names**. If a plan doesn't name it, it doesn't exist.

- **What it is for:** with it, the integration branch receives nothing of the phase until it is whole, and stays a known stable point all that time.
- **How it works:** the agent creates it from the integration branch when the phase's plan is approved. Each branch inside comes out of the phase branch, follows the whole of §4 and returns to it; the next is created **after** the previous one's merge, never stacked. The merges are still whoever maintains the project's.
- **The phase branch is not pushed**, like no temporary branch. It is the price of the integration branch not receiving loose pieces, and it is paid knowingly.
- **A bug that was already in the integration branch** is fixed there, with its own branch, and then brought into the phase branch. **A bug the phase introduced** is fixed inside it.
- **Closing the phase branch is not closing the phase**, if the phase has work outside it, and the commit says so. A message that says too much is corrected with an erratum commit with no files (`git commit --allow-empty`) that names the commit it corrects.
- **It is closed with a phase script**, short and end to end, over the whole phase branch. With it passed, the agent hands over the merge into the integration branch.

### 4.6 Among several: whoever contributes and the review of their *pull requests*

Each person's role is in their profile: **maintains** or **contributes**.

**Whoever contributes follows the same cycle, with one difference: their merge goes through a pull request.**

- **The plan is approved by whoever maintains the project.** The person gets it to them, for example with an issue, and the «approved» that counts is theirs. Without it the branch is not created.
- **They work on their fork**: `origin` is their fork and `upstream` the project's repository. That way nobody but whoever maintains the project writes to the integration branches.
- **On closing, the agent gives them the commands to push their branch and open the pull requests**, one per repository of the branch, each with the link to the other. The person pushes the branch.
- **If the project asks for signed-off commits**, the agent first gives them the command that signs off the whole branch, `git rebase --signoff <integration branch>`. **The person runs it, after reviewing what they are about to send**: with their sign-off they answer for it (§3.3).
- **The merge and the seal of the integration branch** belong to whoever maintains the project. When they merge, the person pulls the integration branch with `git pull`, deletes their branch and then their seal is set.

**Whoever maintains the project reviews with their agent**, with `gh` installed and the GitHub session started by hand, not by the agent:

1. checks out the pull request's branch (`gh pr checkout <number>`);
2. it runs the gate of §4, step 5: format checked, analysis and tests;
3. checks that the plan, the script and the record follow the method;
4. and **leaves the review written** in `notebook/reviews/`: what changes, what it checked, what doesn't add up and whether it recommends approving. It is opened like any document (§3).

**Approving and merging are theirs**: `gh pr merge` and `gh pr review` are forbidden to the agent. If they want the review left as a comment on GitHub, the agent asks every time.

## 5. Kitsune

**The project follows the versions of Kitsune its settings name**, and so does its `kitsune.json`. This agent is version 0.1 of Kitsune with agents, in alpha, written for Base 3.0 and Kitsune for screens 1.0.

- **Read the Base, and if the project follows a recommended form, that form before touching `interface/`**, in the project's versions: [the Base Documentation](../../spec/index.md) and, for an interface with screens, [Kitsune for screens](../../implementations/screens/kitsune-screens.md). The rules of a version, in a single file: its `kitsune-rules.md`. **They are cited by their identifier** (R41, §5.9). The *skills* `kitsune` and `kitsune-screens` say where to read each thing.
- **What the technology adds to how a piece is written** is said by the last chapter of its tutorial, if Kitsune has one; if not, by the documentation of the technology, without changing any rule.
- **Before touching `interface/`, its map**, in the project's `kitsune.json`: what each container is, what it holds and what it is for. What the project declares is also there (the *shared kernel*, the coordinating consumers, the atomic cases), with its exceptions and its open cases.
- **And the project's document**, where the settings say: its domains.
- **What the specification does not cover is an open case** ([§1.4.1 of the Base](../../spec/01-introduction.md#141-a-case-the-base-does-not-cover)). The agent does not decide it: it proposes a solution and asks whoever maintains the project before going on (§5.1).
- **Before saying Kitsune doesn't allow something, cite the rule.** If there is no rule, it is not a prohibition: it is an open case. **A table of what there is is an inventory, not a rule.**
- **Business logic goes in a policy** (`core/rules/policies/`, R41), never in a data rule or in the interface. What can be tested as pure arithmetic is tested on its own; the insurance of a fixed bug is always a regression test.
- **The architecture tests, green before calling a piece of work done.** Those of the Base: in Dart, Kitsune's tool, `kitsune_check_dart`; in another language, those the project writes ([§8.4](../../spec/08-testing.md#84-architecture-tests)); **as long as it does not have them, each delivery says that no test checked the structure**. **Those of the form the project follows**, if it follows one, are written by the agent in the project's language, from the list of that form: a form has no language, and Kitsune has no tool for it. The whole list is written, and **each delivery says which ones of the list the project has and which ones it lacks**. **The exceptions of `kitsune.json` only shrink**: none is added to make the tests pass; if a fault does not fit in the work in progress, say so and ask. Adding an entry to the shared kernel, the coordinators or the atomic cases is a design decision: it is proposed, with its why, and asked. **The map is not changed to make them pass either**: that changes the form of the project, and it is proposed and asked.
- **No deviation**: no layer is invented, no barrel is skipped, no file goes where it is convenient and there is no «just this once». **If the code and the specification don't match, the specification rules.** **In the structure Kitsune rules**, also over the guides or the *skills* of a framework, which are read as a reference of its API.
- **The interface comes from the shared pieces and from the theme or the style constants, never from a copy.** Before writing a control or a component, look for who already has it in what is global to `interface/` (the container its map calls `global`); what has no piece comes from the theme or the constants. And it is contrasted with whatever similar the project already has before delivering the script.
- **The comments of the code go in the project's language**, that of its `kitsune.json`, and the comments explain the **why** and the **alternatives ruled out**.

### 5.1 The open cases

**When it finds one**, the agent says which rules it looked at and proposes a solution that contradicts none. With the approval of whoever maintains the project, it declares it in `openCases` of its `kitsune.json`: the case, the solution and its reason. **An open case does not cover up a fault**: if the code breaks a rule, it is fixed or goes to `exceptions`.

**When the session opens** (§0.1), for each case:

- **If it has no `issue`**, the agent brings it up and offers to draft it, with Kitsune's *Open case* template. **The person sends it**, and then the agent writes its address in `issue`. The text tells the case without naming the project, unless the person wants to. Sending it is recommended, not mandatory.
- **If it has one**, it looks at whether it has been answered and whether there is a version of Kitsune newer than the project's:

| What it finds | What it does |
|---|---|
| Kitsune already covered it: the *issue* was answered with the rule | It proposes applying that rule now |
| A published version covers it | It proposes moving to that version, with its migration guide |
| It is accepted, but not published | It says so and waits: until it is published it may change |
| It is still unanswered | Nothing |

**When there is a solution**, the agent explains it before touching anything: what Kitsune says, how it differs from what the project did, which files would change and with what effects. **The person decides.** If they approve it, the changes are made, the tests pass and the entry is deleted. If not, the case stays open as long as the version the project follows does not cover it; if it already does, it is a fault, and it goes to `exceptions` with the work that will solve it.

## 6. The working folder, the repositories and editing

**The agent does not work inside a repository: it works in the working folder**, which holds the project's repositories and is not a repository. **One working folder, one project**, which can have several repositories:

```
<working folder>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   ← the agents' index files, generated
├── kitsune/            ← this agent: the method, its skills and its templates
├── notebook/           ← the person's notebook: git, no remote
└── repositories/       ← the code: the project's repositories
    ├── <la app>/
    └── <the documentation>/  ← if it goes in a separate repository
```

- **The setup prepares it**, in two parts ([the setup](setup.md)): first the folder and the profile; then, with the project already in `repositories/`, its settings, which the agent proposes by looking at it and the person confirms. **Repeated, it overwrites nothing**: it creates what is missing and brings `kitsune/` and the indexes up to date. **A new version of the agent is installed the same way.**
- **`kitsune/` is not edited by hand**: the setup replaces it. What belongs to the person goes in their profile, and what belongs to the project, in the settings.
- **`notebook/` is a local git repository, with no remote** (§8), with its folders: `plans/`, `records/`, `scripts/`, `reviews/`, `analysis/`, `fixes/`, `references/` and `misc/`. At the root only `CONTEXT.md`, `profile.md`, `settings.md`, `README.md` and `seal.json`.
- **Plans, records and scripts carry the repository in their name**: `plans/<YYYY-MM-DD>-<repo>-<name>.md`, `records/record-<repo>-<name>.md`, `scripts/script-<repo>-<name>.md`.
- **The project's documentation lives in its place**, the one the settings name: a separate repository or a folder of the code's repository. `notebook/` is the working notebook, not the documentation.
- **A new repository of the project** is put in `repositories/` and the second part of the setup is repeated for it.
- **Line endings**: a script that rewrites files keeps the one it finds, so as not to change the disk for no reason, and respects what the project fixes (`.gitattributes`, `.editorconfig`).
- **When editing from a script: on decoded text, never cutting bytes.** The file is read, decoded to UTF-8, replaced **on the text** and encoded again. Searching in the text and cutting the bytes at that index inserts mid-word, because each accented letter takes two bytes.

## 7. When the session closes

**If something shared was touched** (code, `notebook/`, `CONTEXT.md`), `notebook/CONTEXT.md` is updated before finishing. **No program watches it**: the agent does it, always, and if it once does not, the review of the next session discovers it (§0).

### 7.1 The log line

One line at the beginning of the "Session log", **always telling what the agent did from what the person did**: since the commit carries no co-authorship (§3.3), it is the only source of that distinction.

```
- **YYYY-MM-DD · <agent>.** <agent>: <which commits or phases it did>; <name in the profile>: <what they verified, merged or pushed>.
```

The `<agent>` says where the work came from: `claude-code`, `opencode`, and the account, with the prefix the profile gives it.

**In `CONTEXT.md` the ten most recent entries stay**: when one is added, if there are more than ten, the oldest ones move to the very top of `records/log-YYYY-MM.md` of their month (if the file does not exist, it is created with its title).

### 7.2 The "NOW"

**In `CONTEXT.md` the «NOW» stays about now.** When a new one is put in, the previous one is renamed "Before (date)" and moved whole to the very top of `records/previous-nows.md`. **Why:** each branch adds its paragraph, and if nothing takes them out, what matters ends up buried in a file read at the start of every session.

### 7.3 Moving without changing a letter

What leaves `CONTEXT.md`, a log entry or a "Before", **is moved whole, without changing a letter of the text**: it is the history of the project. The only thing that changes is **the targets of its relative links**, because `records/` is one folder further down: `](plans/x.md)` becomes `](../plans/x.md)`, so that they still lead to the same file.

**Afterwards it is checked**, with `git -C notebook diff`, that what was removed from `CONTEXT.md` is exactly what was added in `records/`, except for those links. And `notebook/` is committed (§8).

### 7.4 The seal

In `notebook/seal.json`, and nowhere else: branch and last commit of each repository that moved, whether it is clean, and the date. **Only after the person confirms they ran the merge and the push** they were given. **The seal is never set ahead of something that hasn't happened in git yet**: the next session starts by comparing it, and a seal set ahead sends it to reconcile a gap that doesn't exist.

### 7.5 And if nothing shared was touched

**`CONTEXT.md` is not saved again** out of habit.

## 8. `notebook/` is in git

**It is a local git repository, with no remote:**

- **The agent commits in `notebook/`** at every step that leaves a mark (the plan, the script, the record, `CONTEXT.md`, the seal), with a message that says which step it is. **There is no push**: it has no remote.
- **An accidental change is undone with git** (`git diff`, `git checkout -- <file>`).
- **Temporary files are not committed** (`.gitignore`), and **line endings are not converted** (`.gitattributes`): each file stays byte for byte as it is.
