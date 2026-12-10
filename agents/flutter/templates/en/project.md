# The project

> **What was agreed about the project when the folder was set up.** The agent and its tools read it,
> and the method says *«according to the project»* where one of these values is needed. In a team it
> is the same for everyone: whoever maintains the project can keep it in the documentation, and the
> setup takes it from there (`--proyecto <path>`). It is changed by hand when something changes; the
> setup doesn't touch it again.

- **Project:** {project}
- **Kitsune:** {spec}
- **Kitsune for Flutter:** {implementation}
- **Documentation:** {documentation}
- **Kitsune document:** {kitsune_document}
- **Twin branches:** {twin_branches}
- **Flutter command:** {flutter}
- **Platform:** {platform}
- **Branch prefixes:** {prefixes}
- **Code language:** {code_language}
- **Notebook and commit language:** {notebook_language}

## The repositories

Each one, a folder of the working folder, with its kind (`app`, `docs` or `other`), its integration
branch and where it is cloned from:

{repositories}

## The commands

Those of the method's §4, step 5, with the Flutter command above:

```
{dart} format .
{dart} analyze
{flutter} test
{dart} format --output=none --set-exit-if-changed .
{flutter} run -d {platform}
```

## What each field means

- **Documentation**: a repository of the list, or a folder inside the app.
- **Kitsune document**: the one that explains how this project applies Kitsune (its domains, how its
  `interface/` is split, what it declares and its open cases), with its path from the working folder.
- **Twin branches**: `yes` if the documentation is a separate repository and every branch has its
  twin, with the same name, in it (the method, §4, step 2).
- **Flutter command**: `flutter`, or `fvm flutter` if the project pins its version with `fvm`.
