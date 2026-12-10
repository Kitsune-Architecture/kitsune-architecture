/// The working folder and its parts, taken from where the running tool lives
/// (`<working folder>/kitsune/tools/<tool>.dart`), never from a written path:
/// that way the tools work on any machine, in any folder, on Windows, macOS or
/// Linux.
library;

import 'dart:io';

/// The installed agent: `<working folder>/kitsune/`.
Directory get agentFolder => File.fromUri(Platform.script).parent.parent;

/// The working folder, which holds the agent, `notebook/` and the repositories.
Directory get workingFolder => agentFolder.parent;

/// The local notebook of whoever works here: `<working folder>/notebook/`.
Directory get notebookFolder =>
    Directory('${workingFolder.path}${Platform.pathSeparator}notebook');

/// The language the agent was installed in (`kitsune/LANGUAGE`, written by the
/// setup): `es` or `en`. The notebook, the method and what the tools tell the
/// agent are in it.
String get installedLanguage {
  final f = File('${agentFolder.path}${Platform.pathSeparator}LANGUAGE');
  final code = f.existsSync() ? f.readAsStringSync().trim() : '';
  return code == 'es' ? 'es' : 'en';
}
