/// **The agent of Kitsune with agents, as its repository holds it**: one
/// agent for any technology, only text. The site writes it, in
/// `agents/agent/`, and the repository of the agents carries a copy that an
/// agent reads from a clone, without the site:
///
/// - `VERSION`, the version of Kitsune with agents;
/// - `method/en.md` and `setup/en.md`, its two pages without their
///   frontmatter, and with their relative links leading to the same pages on
///   the site. They are read in English, whatever language the agent speaks;
///   a page that has no English yet, as in a draft, goes in Spanish (`es.md`);
/// - `skills/<name>/SKILL.md`, its skills, byte for byte.
///
/// What else the repository holds (its README, its templates) is its own.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import 'includes.dart';
import 'markdown.dart';
import 'repo.dart';

/// The folder of the agent's pages, inside the folder of Kitsune with agents.
const agentFolder = 'agent';

/// The pages of the agent that its repository carries, by the folder they go
/// to: `method/en.md` is `agents/agent/method.md` in English.
const agentPages = ['method', 'setup'];

/// The languages a page of the agent is looked for in: the first that has it is
/// the only one its repository carries.
final agentLanguages = ['en', DocsRepo.sourceLanguage];

/// The folders of the repository of the agents that come from the site: each
/// file in them is one of [agentFiles], and nothing else.
const agentCopied = ['method', 'setup', 'skills'];

/// Kitsune with agents with the one agent: its draft, while it is written for
/// the draft of the spec, or else the current one, if it has its folder.
Edition? agentEdition(DocsRepo repo) {
  final agents = repo.agents;
  if (agents == null) return null;
  for (final ed in [?agents.draft, agents]) {
    final folder = p.posix.join(ed.path ?? 'agents', agentFolder);
    final index = p.join(
      repo.root,
      DocsRepo.docsFolder,
      DocsRepo.sourceLanguage,
      folder,
      'index.md',
    );
    if (File(index).existsSync()) return ed;
  }
  return null;
}

/// The files of the repository of the agents that come from the site, by
/// their path in it, as they have to be for [ed] (see [agentEdition]).
Map<String, String> agentFiles(DocsRepo repo, Edition ed) {
  final site = repo.versions?['site']?.toString() ?? '';
  final folder = p.posix.join(ed.path ?? 'agents', agentFolder);
  final out = <String, String>{'VERSION': '${ed.version}\n'};
  for (final page in agentPages) {
    for (final language in agentLanguages) {
      final path = '$folder/$page.md';
      final file = File(p.join(repo.root, DocsRepo.docsFolder, language, path));
      if (!file.existsSync()) continue;
      out['$page/$language.md'] = forOutside(
        normalizeNewlines(file.readAsStringSync()),
        site.isEmpty ? '' : '$site$language/$path',
      );
      break;
    }
  }
  final skills = p.join(
    repo.root,
    ed.isDraft ? DocsRepo.draftSkillsPath(ed.spec) : DocsRepo.skillsPath,
  );
  if (Directory(skills).existsSync()) {
    for (final f in repo.filesUnder(skills)) {
      if (p.posix.basename(f) != 'SKILL.md') continue;
      out['skills/$f'] = normalizeNewlines(
        File(p.join(skills, f)).readAsStringSync(),
      );
    }
  }
  return out;
}

/// [page] as it is read outside the site: without its frontmatter, and with
/// each relative link leading to the same page of the site, read from
/// [address], the page's own file on the site (`…/es/agents/agent/setup.md`).
/// What is inside code is left as it is.
String forOutside(String page, String address) {
  var text = page;
  if (text.startsWith('---')) {
    final end = text.indexOf('\n---', 3);
    text = text.substring(text.indexOf('\n', end + 1) + 1).trimLeft();
  }
  if (address.isEmpty) return text;
  final base = Uri.parse(address);
  final link = RegExp(r'\]\(([^)\s#][^)\s]*)\)');
  final fence = RegExp(r'^[\s>]*```');
  String absolute(Match m) {
    final target = m.group(1)!;
    if (RegExp(r'^[a-z][a-z0-9+.-]*:').hasMatch(target)) return m.group(0)!;
    final hash = target.indexOf('#');
    var path = hash < 0 ? target : target.substring(0, hash);
    final fragment = hash < 0 ? '' : target.substring(hash);
    path = base.resolve(path).toString();
    if (path.endsWith('/index.md')) {
      path = path.substring(0, path.length - 'index.md'.length);
    } else if (path.endsWith('.md')) {
      path = '${path.substring(0, path.length - 3)}/';
    }
    return ']($path$fragment)';
  }

  final lines = text.split('\n');
  var inCode = false;
  for (var i = 0; i < lines.length; i++) {
    if (fence.hasMatch(lines[i])) {
      inCode = !inCode;
      continue;
    }
    if (inCode) continue;
    lines[i] = _outsideCode(
      lines[i],
      (part) => part.replaceAllMapped(link, absolute),
    );
  }
  return lines.join('\n');
}

/// [line] with [change] applied to what is outside its inline code.
String _outsideCode(String line, String Function(String) change) {
  final parts = line.split('`');
  return [
    for (var i = 0; i < parts.length; i++)
      i.isEven ? change(parts[i]) : parts[i],
  ].join('`');
}

/// What does not match in the clone of the repository of the agents, at the
/// tag of [ed], against [agentFiles]: by file, why.
Map<String, String> agentDifferences(
  DocsRepo repo,
  Edition ed,
  ExampleSource source,
  ExampleRepo clone,
) {
  final wanted = agentFiles(repo, ed);
  final out = <String, String>{};
  for (final MapEntry(key: path, value: text) in wanted.entries) {
    final (got, _) = source.file(clone, path);
    if (got == null) {
      out[path] = 'missing at ${clone.tag}';
    } else if (got != text) {
      out[path] = 'differs from the site at ${clone.tag}';
    }
  }
  for (final path in source.filesAt(clone)) {
    final top = path.split('/').first;
    if (agentCopied.contains(top) && !wanted.containsKey(path)) {
      out[path] = 'is not on the site';
    }
  }
  return out;
}

/// Writes [agentFiles] into the folder [into], a clone of the repository of
/// the agents, and takes away from its [agentCopied] folders what the site
/// no longer has. Returns what it wrote and what it took away.
(List<String>, List<String>) writeAgent(
  DocsRepo repo,
  Edition ed,
  String into,
) {
  final wanted = agentFiles(repo, ed);
  final written = <String>[];
  for (final MapEntry(key: path, value: text) in wanted.entries) {
    final file = File(p.join(into, path));
    if (file.existsSync() && file.readAsStringSync() == text) continue;
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(text);
    written.add(path);
  }
  final removed = <String>[];
  for (final top in agentCopied) {
    final dir = Directory(p.join(into, top));
    if (!dir.existsSync()) continue;
    for (final f in dir.listSync(recursive: true).whereType<File>()) {
      final path = p.posix.joinAll(p.split(p.relative(f.path, from: into)));
      if (!wanted.containsKey(path)) {
        f.deleteSync();
        removed.add(path);
      }
    }
  }
  return (written, removed);
}
