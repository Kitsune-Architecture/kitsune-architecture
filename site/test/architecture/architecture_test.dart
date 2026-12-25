/// The site against [Kitsune for screens](../../content/en/implementations/screens/kitsune-screens.md)
/// and what Jaspr adds, as the Jaspr tutorial gathers it (*Jaspr and Dart*):
/// what can be checked by reading the code, without running it.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// A file of `lib/`, by its path from `lib/` with `/`.
typedef _File = ({String path, String code});

/// **The domains declared as shared kernel** (§5.10): the only ones another
/// may know. There is none here.
const Set<String> _kernel = {};

/// The name of the package, to resolve its imports. **It is read from its
/// `pubspec.yaml`**, not written here: so these tests work as they are in any
/// project.
final String _package =
    'package:${RegExp(r'^name:\s*(\S+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)}/';

void main() {
  final files = _files();
  final byPath = {for (final f in files) f.path: f};

  /// The files of `lib/` that [file] imports, exports or takes as a part.
  Iterable<String> uses(_File file) sync* {
    for (final m in RegExp(
      r"^(?:import|export|part)\s+'([^']+)'",
      multiLine: true,
    ).allMatches(file.code)) {
      final uri = m[1]!;
      if (uri.startsWith(_package)) {
        yield uri.substring(_package.length);
      } else if (!uri.contains(':')) {
        yield p.posix.normalize(p.posix.join(p.posix.dirname(file.path), uri));
      }
    }
  }

  /// The packages and SDK libraries [file] imports.
  Iterable<String> libraries(_File file) =>
      RegExp(r"^import\s+'((?:dart:|package:)[^']+)'", multiLine: true)
          .allMatches(file.code)
          .map((m) => m[1]!)
          .where((uri) => !uri.startsWith(_package));

  bool isClient(_File f) =>
      f.code.contains(RegExp(r'^@client', multiLine: true));

  group('the barrels', () {
    test('every import goes in by the barrel it must (§3.3)', () {
      // From outside a container, one goes in by its barrel: the one of the
      // highest container that holds what is imported and not the importer.
      // The files of a container/ use the barrel of their parent.
      final found = <String>[];
      for (final f in files) {
        final from = p.posix.split(p.posix.dirname(f.path))
          ..removeWhere((s) => s == '.');
        for (final used in uses(f)) {
          if (!byPath.containsKey(used)) continue;
          final to = p.posix.split(p.posix.dirname(used))
            ..removeWhere((s) => s == '.');
          var k = 0;
          while (k < from.length && k < to.length && from[k] == to[k]) {
            k++;
          }
          if (k == to.length || to[k] == 'container') continue;
          final barrel = _barrelOf(to.take(k + 1).join('/'), byPath.keys);
          if (used != barrel) found.add('${f.path} → $used ($barrel)');
        }
      }
      _none(found);
    });

    test(
      'a container/ groups two files or more, and is the last level (R7)',
      () {
        // A file alone is its own barrel: no container/ and no separate barrel
        // (§3.2). A view with a single sub-view in container/ is not looked at
        // here.
        final found = <String>[];
        final generic = {
          for (final f in files)
            ?RegExp('^(.*)/container/').firstMatch(f.path)?[1],
        };
        for (final parent in generic) {
          final inside = [
            for (final f in files)
              if (f.path.startsWith('$parent/container/')) f.path,
          ];
          final deep = inside.where(
            (path) => p.posix.dirname(path) != '$parent/container',
          );
          found.addAll(deep);
          final own = files.where((f) => p.posix.dirname(f.path) == parent);
          if (inside.length == 1 && own.every(_isBarrel)) {
            found.add(inside.single);
          }
        }
        _none(found);
      },
    );

    test('the name of a file carries its position (R39)', () {
      // In core/, configs/ and app/. In the screens and in shared/, «the owner
      // goes in the name» measures it, adding the chain of the screen.
      final found = [
        for (final f in files)
          if (_positionOf(f.path) case final position?
              when !position.hasMatch(p.posix.basenameWithoutExtension(f.path)))
            f.path,
      ];
      _none(found);

      // And it sees what it has to see: from the inside out, with the exact
      // name of each folder, and the sub-layer at the end in app/ too.
      bool fits(String path) =>
          _positionOf(path)!.hasMatch(p.posix.basenameWithoutExtension(path));
      expect(
        fits('core/uses/services/docs/reader/reader_docs_service_use.dart'),
        isTrue,
      );
      expect(
        fits('core/uses/services/docs/reader/docs_reader_service_use.dart'),
        isFalse,
      );
      expect(
        fits(
          'core/infra/database/tables/container/docs_table_database_infra.dart',
        ),
        isFalse,
      );
      expect(fits('core/rules/policies/policies_rules.dart'), isTrue);
      expect(fits('interface/app/router/pages/pages_router.dart'), isFalse);
      expect(fits('interface/app/router/pages/pages_router_app.dart'), isTrue);
    });
  });

  group('§6.3 · §5.2', () {
    test('a name with the suffix of an element is its file\u2019s (§6.3)', () {
      // In core/ and configs/. What does not carry the suffix is a member of the
      // element of its file. The file of the response and the variants of a
      // `sealed` class of the same file are left out.
      _none(_falseElements(files));

      const notes = 'core/rules/data/notes/notes_data_rule.dart';
      const key = 'core/rules/data/notes/container/key_notes_data_rule.dart';
      expect(
        _falseElements([
          (
            path: notes,
            code:
                'final class NotesDataRule {}\nenum StatusNotesDataRule { open }\n'
                'typedef StepNotes = ({String id});',
          ),
          (
            path: key,
            code:
                'sealed class KeyNotesDataRule {}\n'
                'final class OrderKeyNotesDataRule extends KeyNotesDataRule {}',
          ),
        ]),
        ['$notes · StatusNotesDataRule'],
      );
    });

    test('an element of core/ is declared only in core/ (§6.3)', () {
      // A type with its suffix is that element: the interface does not invent
      // a piece of data the core does not have.
      _none(_coreOutside(files));
      const logic = 'interface/pages/users/logic/users_logic_users.dart';
      expect(
        _coreOutside([
          (
            path: logic,
            code: 'class AdminDataRule {}\nclass UsersLogicUsers {}',
          ),
          (
            path: 'core/rules/data/users/users_data_rule.dart',
            code: 'final class UsersDataRule {}',
          ),
        ]),
        ['$logic · AdminDataRule'],
      );
    });

    test('only a logic reads an injection, and a helper names no '
        'consumer', () {
      // As in Kitsune for Flutter (F11, F19): a single door to core/ in the
      // interface. What a helper needs from the core reaches it as a function,
      // built by the logic that calls it.
      _none(_injectionsOutside(files));
      expect(
        _injectionsOutside([
          (
            path: 'interface/shared/logic/docs/docs_logic_shared.dart',
            code: 'final docs = docsInjectionShared();',
          ),
          (
            path: 'interface/pages/home/views/hero/hero_view_home.dart',
            code: 'final docs = docsInjectionShared();',
          ),
          (
            path: 'interface/shared/helpers/fit/fit_helper_shared.dart',
            code:
                'List<int> fit(DocsConsumerRule docs) => [];\n'
                'List<int> fill(bool Function(int) keepsOf) => [];',
          ),
        ]),
        [
          'interface/pages/home/views/hero/hero_view_home.dart · docsInjectionShared',
          'interface/shared/helpers/fit/fit_helper_shared.dart · DocsConsumerRule',
        ],
      );
    });

    test('a part of a service does not leave it (§5.2)', () {
      // It lives in a container/, implements no contract, and nothing outside
      // that container/ names it or exports it. There is none here.
      _none(_loosenedParts(files));

      const domain = 'core/uses/services/notes';
      const part = '$domain/container/trash_part_notes_service_use.dart';
      const _File trash = (
        path: part,
        code: 'final class TrashPartNotesServiceUse {}',
      );
      const _File owner = (
        path: '$domain/container/notes_service_use.dart',
        code: 'final _trash = TrashPartNotesServiceUse();',
      );
      _none(_loosenedParts([trash, owner]));
      expect(
        _loosenedParts([
          trash,
          owner,
          (
            path: '$domain/notes_services_uses.dart',
            code: "export 'container/trash_part_notes_service_use.dart';",
          ),
          (
            path: 'core/uses/services/trash_part_notes.dart',
            code: 'final trash = TrashPartNotesServiceUse();',
          ),
          (
            path: '$domain/copy_part_notes_service_use.dart',
            code: 'final class CopyPartNotesServiceUse implements CopyServiceRule {}',
          ),
        ]),
        [
          '$domain/notes_services_uses.dart · $part',
          'core/uses/services/trash_part_notes.dart · TrashPartNotesServiceUse',
          '$domain/copy_part_notes_service_use.dart · outside a container/',
          '$domain/copy_part_notes_service_use.dart · CopyServiceRule',
        ],
      );
    });
  });

  group('the domains', () {
    /// The domain of `rules/` a file belongs to.
    String? domainOf(String path) =>
        RegExp(r'^core/rules/(?:data|policies)/(\w+)/').firstMatch(path)?[1];

    final declared = _declarations(files);

    /// The types [f] uses. Any name: a member, such as an enum, does not
    /// carry the suffix of the element (§6.3).
    Iterable<String> names(_File f) => {
      for (final m in RegExp(r'\b[A-Z]\w*\b').allMatches(_withoutText(f.code)))
        m[0]!,
    };

    /// What each domain of [folder] imports or uses from another one outside
    /// the kernel. A barrel above reaches them all, so the names are looked
    /// at too.
    List<String> foreign(String folder, {Set<String>? of}) => [
      for (final f in files.where((f) => f.path.startsWith(folder)))
        if (RegExp('^$folder(\\w+)/').firstMatch(f.path)?[1] case final own?
            when of == null || of.contains(own)) ...[
          for (final used in uses(f))
            if (domainOf(used) case final other?
                when other != own && !_kernel.contains(other))
              '${f.path} → $used',
          for (final name in names(f))
            if (domainOf(declared[name] ?? '') case final other?
                when other != own && !_kernel.contains(other))
              '${f.path} · $name ($other)',
        ],
    ];

    /// What [folder] imports from outside `rules/`.
    List<String> outside(String folder, {Set<String>? of}) => [
      for (final f in files.where((f) => f.path.startsWith(folder)))
        if (of == null ||
            of.contains(RegExp('^$folder(\\w+)/').firstMatch(f.path)?[1]))
          for (final used in uses(f))
            if (RegExp('^(?:core/(?:uses|infra)|interface)/').hasMatch(used))
              '${f.path} → $used',
    ];

    test('a response is resolved with .resolve() (R21)', () {
      _none([
        for (final f in files.where(
          (f) => !f.path.endsWith('responses_rules.dart'),
        ))
          for (final m in RegExp(
            r'\b(?:is|as|case)\s+((?:Success|Failure)ResponseRule)',
          ).allMatches(_withoutText(f.code)))
            '${f.path} · ${m[1]}',
      ]);
    });

    test('a data rule does not know the one of another domain (R38)', () {
      _none(foreign('core/rules/data/'));
    });

    test('a policy only knows its domain and the kernel (R43)', () {
      _none([
        ...foreign('core/rules/policies/'),
        ...outside('core/rules/policies/'),
      ]);
    });

    test(
      'a service use does not use the rules of another domain (§5.9, R44, R47)',
      () {
        // Except in a declared atomic case, and there is none here.
        _none(foreign('core/uses/services/'));
      },
    );

    test('a domain of the kernel only knows the kernel (§8.4)', () {
      expect(
        _kernel.difference({for (final f in files) ?domainOf(f.path)}),
        isEmpty,
        reason: 'Domains of the kernel that do not exist in rules/.',
      );
      _none([
        for (final folder in const [
          'core/rules/data/',
          'core/rules/policies/',
        ]) ...[
          ...foreign(folder, of: _kernel),
          ...outside(folder, of: _kernel),
        ],
      ]);
    });
  });

  group('the two environments', () {
    test('what reaches the browser does not import directly what only '
        'exists while generating: it imports it with @Import.onServer', () {
      // From every @client piece, everything it imports, however far.
      const forbidden = [
        'dart:io',
        'dart:ffi',
        'package:jaspr/server.dart',
        'package:jaspr_content/',
        'package:docs_check/',
        'package:watcher/',
      ];
      final found = <String>[];
      for (final client in files.where(isClient)) {
        final seen = <String>{};
        final queue = [client.path];
        while (queue.isNotEmpty) {
          final path = queue.removeLast();
          if (!seen.add(path)) continue;
          final file = byPath[path];
          if (file == null) continue;
          for (final uri in libraries(file)) {
            if (forbidden.any(uri.startsWith)) {
              found.add('${client.path} → $path → $uri');
            }
          }
          queue.addAll(uses(file));
        }
      }
      _none(found);
    });

    test('a @client piece, by the names it uses, never reaches a piece of '
        'generation (R14)', () {
      // Everything compiles in both environments; what keeps them apart is
      // who instantiates. It follows the names, not the imports.
      final declared = _declarations(files);
      final found = <String>[];
      for (final client in files.where(isClient)) {
        final seen = <String>{};
        final queue = [client.path];
        while (queue.isNotEmpty) {
          final path = queue.removeLast();
          if (!seen.add(path)) continue;
          final file = byPath[path]!;
          if (file.code.contains('@Import.onServer')) {
            found.add('${client.path} → $path');
          }
          final code = _withoutText(file.code);
          for (final m in RegExp(r'\b[A-Za-z_]\w*\b').allMatches(code)) {
            final at = declared[m[0]];
            if (at != null && at != path) queue.add(at);
          }
        }
      }
      _none(found);
    });
  });

  group('core/', () {
    test('rules/ knows no framework and no disk (R31)', () {
      final found = [
        for (final f in files.where((f) => f.path.startsWith('core/rules/')))
          for (final uri in libraries(f))
            if (uri.startsWith('package:') || uri == 'dart:io')
              '${f.path} → $uri',
      ];
      _none(found);
    });

    test('only infra/ reaches the disk or the network, each one with what its '
        'environment has; of Jaspr, only infra/ knows something: its '
        'annotation @Import (R31, R16)', () {
      const ofAnEnvironment = [
        'dart:io',
        'dart:js_interop',
        'package:web/',
        'package:universal_web/',
        'package:docs_check/',
        'package:watcher/',
      ];
      final found = [
        for (final f in files.where((f) => f.path.startsWith('core/')))
          for (final uri in libraries(f))
            if ((uri.startsWith('package:jaspr') &&
                    !(f.path.startsWith('core/infra/') &&
                        f.code.contains(
                          "import 'package:jaspr/jaspr.dart' show Import;",
                        ))) ||
                (ofAnEnvironment.any(uri.startsWith) &&
                    !f.path.startsWith('core/infra/')))
              '${f.path} → $uri',
      ];
      _none(found);
    });

    test('core/ never imports the interface or the configs of an '
        'environment', () {
      final found = [
        for (final f in files.where((f) => f.path.startsWith('core/'))) ...[
          for (final used in uses(f))
            if (used.startsWith('interface/')) '${f.path} → $used',
          for (final m in RegExp(
            r'\b\w+EnvironmentConfig\b',
          ).allMatches(f.code.replaceAll(RegExp(r'//.*'), '')))
            '${f.path} · ${m[0]}',
        ],
      ];
      _none(found);
    });

    test('infra/ knows no other element of core/ (R16)', () {
      final found = [
        for (final f in files.where((f) => f.path.startsWith('core/infra/')))
          for (final used in uses(f))
            if (used.startsWith('core/') && !used.startsWith('core/infra/'))
              '${f.path} → $used',
      ];
      _none(found);
    });

    test('a data rule has a private constructor and factories (R22)', () {
      final found = <String>[];
      for (final f in files.where(
        (f) => f.path.startsWith('core/rules/data/'),
      )) {
        for (final m in RegExp(
          r'^final class (\w+)',
          multiLine: true,
        ).allMatches(f.code)) {
          if (!f.code.contains('${m[1]}._(')) found.add('${f.path} · ${m[1]}');
        }
      }
      _none(found);
    });

    test('a data rule carries no place on the disk (§5.7, R31)', () {
      final found = [
        for (final f in files.where(
          (f) => f.path.startsWith('core/rules/data/'),
        ))
          for (final m in RegExp(
            r'final\s+String\??\s+(\w*(?:[Dd]ir|[Ff]ile|[Rr]oot|[Ff]older)\w*)\s*;',
          ).allMatches(f.code))
            '${f.path} · ${m[1]}',
      ];
      _none(found);
    });

    test('the error boundary records what it catches (§5.3)', () {
      final found = [
        for (final f in files.where(
          (f) => f.path.startsWith('core/uses/services/'),
        ))
          if (_catches.allMatches(f.code).length >
              '_log.error('.allMatches(f.code).length)
            f.path,
      ];
      _none(found);
      // It catches a `catch` and, in a stream, its `handleError:` or its
      // `onError:`; and it sees them.
      expect(
        _catches.allMatches('handleError: (e, s, sink) {}, onError: (e) {}'),
        hasLength(2),
      );
    });
  });

  group('interface/', () {
    test('it does not read the source: no disk, no network, no loader '
        'that reads (R13)', () {
      final found = <String>[];
      for (final f in files.where((f) => f.path.startsWith('interface/'))) {
        for (final uri in libraries(f)) {
          if (uri == 'dart:io' ||
              uri.startsWith('package:docs_check/') ||
              uri.startsWith('package:watcher/') ||
              uri.startsWith('package:http/')) {
            found.add('${f.path} → $uri');
          }
        }
        final code = f.code.replaceAll(RegExp(r'//.*'), '');
        for (final m in RegExp(
          r'\.fetch\(|\bXMLHttpRequest\b|\b(?:Filesystem|Github)Loader\b',
        ).allMatches(code)) {
          found.add('${f.path} · ${m[0]}');
        }
      }
      _none(found);
    });

    test('of core/ it only names consumers, data rules and responses; the '
        'injections instantiate the rest (R13, R14, R42)', () {
      final found = <String>[];
      for (final f in files.where(
        (f) =>
            f.path.startsWith('interface/') && !f.path.contains('/injections/'),
      )) {
        final code = f.code.replaceAll(RegExp(r'//.*'), '');
        for (final m in RegExp(
          r'\b\w+(?:ServiceUse|ServiceRule|OriginUse|AdapterUse|PolicyRule|Infra)\b',
        ).allMatches(code)) {
          found.add('${f.path} · ${m[0]}');
        }
      }
      _none(found);
    });

    test('a @client piece receives no data rule (R31, R37)', () {
      final found = [
        for (final f in files.where(isClient))
          for (final m in RegExp(
            r'final\s+([\w<>?, ]*DataRule\w*)',
          ).allMatches(f.code))
            '${f.path} · ${m[1]}',
      ];
      _none(found);
    });

    test('a component is independent: no logic, core, injection, helper, '
        'texts or state', () {
      // It goes into shared/ by its barrel, like everything else (§3.3), and
      // that barrel also brings what it cannot use: what is looked at is the
      // names it uses. A name it declares itself is its own.
      final foreign = RegExp('/(?:logic|injections|helpers|texts)/');
      final declared = _declarations(files);
      final found = <String>[];
      for (final f in files.where((f) => f.path.contains('/components/'))) {
        for (final used in uses(f)) {
          if (used.startsWith('core/') ||
              (foreign.hasMatch(used) && !used.contains('/components/'))) {
            found.add('${f.path} → $used');
          }
        }
        final code = _withoutText(f.code);
        for (final name in {
          for (final m in RegExp(r'\b[A-Za-z]\w*\b').allMatches(code)) m[0]!,
        }) {
          final at = declared[name];
          if (at != null &&
              at.startsWith('interface/') &&
              foreign.hasMatch(at) &&
              !at.contains('/components/') &&
              !_declares(code, name)) {
            found.add('${f.path} · $name ($at)');
          }
        }
        for (final uri in libraries(f)) {
          if (uri.contains('riverpod')) found.add('${f.path} → $uri');
        }
      }
      _none(found);
    });

    test('a component does not have the levels of a view', () {
      // Its inner pieces are named by their role, without `View`, `SubView`
      // or `PartView`: the level as a segment, not inside another word
      // (`ViewportFrame` does not carry it).
      final found = [
        for (final f in files.where((f) => f.path.contains('/components/')))
          for (final m in RegExp(
            r'\b\w*View(?![a-z])\w*',
          ).allMatches(_withoutText(f.code)))
            '${f.path} · ${m[0]}',
      ];
      _none(found);
    });

    test('the owner goes in the name, at the end', () {
      // The file and the public types carry the chain of their path up to the
      // sub-layer: `TocViewDocDocs`. The owner does not name itself. What is
      // private or generated is left out.
      final found = <String>[];
      for (final f in files) {
        final owners = _ownersOf(f.path);
        if (owners == null || _isBarrel(f)) continue;
        final head = owners.first;
        final tail = owners.skip(1);
        final file = p.posix.basenameWithoutExtension(f.path);
        final own = RegExp(
          '(?:^|_)$head(?:_(?:page|layout|view|sub_view|component|logic|dialog|helper|extension|injection|output|text))?'
          '${tail.map((o) => '_$o').join()}\$',
        );
        if (!own.hasMatch(file)) found.add(f.path);
        final named = RegExp(
          '${_pascal(head)}(?:Page|Layout|View|SubView|Component|Logic|Dialog|Helper|Extension|Injection|Output|Text)?'
          '${tail.map(_pascal).join()}\$',
        );
        for (final m in RegExp(
          r'^(?:(?:abstract|final|sealed|base|interface|mixin)\s+)*'
          r'(?:class|mixin|enum|typedef|extension type)\s+([A-Z]\w*)',
          multiLine: true,
        ).allMatches(f.code)) {
          if (!named.hasMatch(m[1]!)) found.add('${f.path} · ${m[1]}');
        }
      }
      _none(found);
    });

    test('a name with the type of a piece is its file\u2019s (§6.3)', () {
      // In interface/, a public type that claims to be a logic, a component, a
      // view… is called like the file, and there is only one.
      _none(_falsePieces(files));

      // And it sees it, without mistaking a domain called like a type (`layout/`).
      expect(
        _falsePieces([
          (
            path:
                'interface/pages/editor/logic/layout/layout_logic_editor.dart',
            code:
                'class LayoutLogicEditor {}\nenum EdgeLayoutEditor { start }\n'
                'class StateLayoutLogicEditor {}',
          ),
          // The own file of a screen does not repeat its owner.
          (
            path: 'interface/pages/editor/editor_page.dart',
            code: 'class EditorPage {}\nclass OtherPage {}',
          ),
        ]),
        [
          'interface/pages/editor/logic/layout/layout_logic_editor.dart · StateLayoutLogicEditor',
          'interface/pages/editor/editor_page.dart · OtherPage',
        ],
      );
    });

    test('nothing goes sideways: no sub-view places another, nor does one or a part in the file of the view (F14)', () {
      _none(_sideways(files));

      // The scope of the shape places the text and its marks, and in the file of
      // the view a sub-view places the shape. The view does place its scopes, and
      // each scope, its own.
      expect(
        _sideways(_format),
        unorderedEquals([
          '$_shape · TextSubViewFormatEditor',
          '$_shape · MarksSubViewTextFormatEditor',
          '$_formatFolder/format_view_editor.dart · _bodySubViewFormatEditor · ShapeSubViewFormatEditor',
          // A part, not even the view; and a method with a level is a piece of
          // the view, even inside its class. `build`, a method without a level,
          // a data class and a registry belong to the view.
          '$_formatFolder/format_view_editor.dart · _r · rowPartViewTextFormatEditor',
          '$_formatFolder/format_view_editor.dart · _barPartViewFormatEditor · ShapeSubViewFormatEditor',
        ]),
      );
    });

    test('a view that only another view builds is its scope, or the page places it (F8)', () {
      _none(_builtByOne(files));
      // The header is placed only by the explorer. The browser is placed by the
      // page, and the explorer only uses a static of it; the card is placed by
      // the page and the explorer, this one through a named constructor.
      expect(_builtByOne(_built), [
        '$_explorer · HeaderViewEditor · a sub-view of whoever places it, or the page places it',
      ]);
    });

    test('nothing is mixed into the views (F16)', () {
      _none(_mixins(files));
      expect(_mixins(_built), [
        '$_editor/views/node_menu/node_menu_view_editor.dart · NodeMenuViewEditor',
      ]);
    });

    test('a piece used only by its file is private (F15)', () {
      _none(_hidden(files));
      // A `@client` piece is public because Jaspr names it from what it generates.
      expect(_hidden(_format), [
        '$_formatFolder/text/text_sub_view_format_editor.dart · RulerSubViewTextFormatEditor',
      ]);
    });

    test('a piece has no public statics, except its entry (F15)', () {
      _none(_statics(files));
      expect(_statics(_format), [
        for (final member in ['gap', 'inner', 'later'])
          '$_formatFolder/text/text_sub_view_format_editor.dart · '
              'MarksSubViewTextFormatEditor.$member',
      ]);
    });

    test('what a view declares loose and public is a piece or an entry (F17)', () {
      _none(_loose(files));
      // The table calculates where the caret falls, puts its pieces in
      // another's list and keeps a constant: none of that is a piece. The layer
      // carries its level though it returns a record, and the view places it;
      // the dialog opens its piece; what paints, its styles and what is private
      // do not count. And the layer, by its level, counts in *Nothing goes
      // sideways*: the table does not place it.
      const manuscript = 'interface/pages/editor/views/manuscript';
      const table = '$manuscript/table/table_sub_view_manuscript_editor.dart';
      const cell =
          '$manuscript/table/container/cell_part_view_table_manuscript_editor.dart';
      const List<_File> loose = [
        (
          path: '$manuscript/manuscript_view_editor.dart',
          code:
              'class ManuscriptViewEditor extends StatelessComponent {}\n'
              'Component _a() => layerSubViewManuscriptEditor(1).front;',
        ),
        (
          path: table,
          code:
              'class TableSubViewManuscriptEditor extends StatelessComponent {}\n'
              'Component rowTableManuscriptEditor() => div([]);\n'
              'int? spotTableManuscriptEditor(int at) => null;\n'
              'void freeTableManuscriptEditor(\n'
              '  List<Component> into, {\n'
              '  required double width,\n'
              '}) {\n'
              '  into.add(TableSubViewManuscriptEditor());\n'
              '}\n'
              'const double gapTableManuscriptEditor = 4;\n'
              '@css\n'
              'final stylesTableManuscriptEditor = [];\n'
              'double _width(double cm) => cm * 2;',
        ),
        (
          path: '$manuscript/layer/layer_sub_view_manuscript_editor.dart',
          code:
              'class LayerSubViewManuscriptEditor extends StatelessComponent {}\n'
              '({List<Component> behind, List<Component> front})\n'
              'layerSubViewManuscriptEditor(double scale) =>\n'
              '    (behind: [], front: []);',
        ),
        (
          path: 'interface/shared/dialogs/ask/ask_dialog_shared.dart',
          code:
              'Future<bool?> askDialogShared(BuildContext context) =>\n'
              '    showDialog(builder: (context) => const _FormSubViewAsk());\n'
              'class _FormSubViewAsk extends StatelessComponent {}',
        ),
        (
          path: cell,
          code: 'Component _b() => layerSubViewManuscriptEditor(1).front;',
        ),
      ];
      expect(
        _loose(loose),
        unorderedEquals([
          '$table · spotTableManuscriptEditor',
          '$table · freeTableManuscriptEditor',
          '$table · gapTableManuscriptEditor',
        ]),
      );
      expect(_sideways(loose), ['$cell · layerSubViewManuscriptEditor']);
    });

    test('a piece of a screen is used only by its screen', () {
      // Nothing outside a layout or a page imports what is inside it, except
      // its door: its file and, in a layout, its pages.
      final found = <String>[];
      for (final f in files) {
        for (final used in uses(f)) {
          final screen = _screenOf(used);
          if (screen == null || screen == _screenOf(f.path)) continue;
          final rest = used.substring(screen.length);
          final opens =
              !rest.contains('/') ||
              RegExp(r'^pages/(?:\w+/)?[^/]+\.dart$').hasMatch(rest);
          if (!opens) found.add('${f.path} → $used');
        }
      }
      _none(found);
    });

    test('the door of a screen only lets its pages out', () {
      // A layout exports its pages, because the router has to name them, and a
      // page exports nothing of its own: what they exported would be reached
      // from anywhere by their barrel, and the test above would not see it.
      final pages = RegExp(r'^pages/(?:\w+/)?[^/]+\.dart$');
      final found = <String>[];
      for (final f in files) {
        final screen = _screenOf(f.path);
        if (screen == null) continue;
        final rest = f.path.substring(screen.length);
        if (rest.contains('/') && !pages.hasMatch(rest)) continue;
        final page = RegExp(r'^pages/\w+/').hasMatch(rest);
        for (final m in RegExp(
          r"^export\s+'([^']+)'",
          multiLine: true,
        ).allMatches(f.code)) {
          final uri = m[1]!;
          final target = uri.startsWith(_package)
              ? uri.substring(_package.length)
              : p.posix.normalize(p.posix.join(p.posix.dirname(f.path), uri));
          if (page ||
              !target.startsWith(screen) ||
              !pages.hasMatch(target.substring(screen.length))) {
            found.add('${f.path} → $target');
          }
        }
      }
      _none(found);
    });

    test('an injection only wires: no conditions', () {
      final found = [
        for (final f in files.where((f) => f.path.contains('/injections/')))
          if (RegExp(r'\b(if|switch)\s*\(|\?\s*[^.?]')
              .hasMatch(f.code.replaceAll(RegExp(r'//.*'), '')))
            f.path,
      ];
      _none(found);
    });

    test('a piece is named after its file', () {
      // `board_sub_view_welcome_home_docs.dart` holds
      // `BoardSubViewWelcomeHomeDocs`.
      final found = <String>[];
      for (final f in files.where(
        (f) =>
            f.path.startsWith('interface/') &&
            RegExp(r'_(component|view|sub_view|page|layout)_')
                .hasMatch('${p.posix.basenameWithoutExtension(f.path)}_'),
      )) {
        final name = p.posix
            .basenameWithoutExtension(f.path)
            .split('_')
            .map((w) => w[0].toUpperCase() + w.substring(1))
            .join();
        if (!f.code.contains(RegExp('class $name\\b'))) found.add(f.path);
      }
      _none(found);
    });

    test('the styles of a piece hang from its root class', () {
      // Every selector of a piece's @css starts with its class in
      // kebab-case, and its keyframes carry its name. Global rules live in
      // app/.
      final found = <String>[];
      for (final f in files.where(
        (f) => f.code.contains('@css') && !f.path.startsWith('interface/app/'),
      )) {
        final name = RegExp(
          r'class (\w+) extends (?:Stateless|Stateful)Component',
        ).firstMatch(f.code)?[1];
        if (name == null) {
          found.add('${f.path} · no component');
          continue;
        }
        final root = name
            .replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]!.toLowerCase()}')
            .substring(1);
        final code = f.code.replaceAll(RegExp(r"'\s*\n\s*'"), '');
        for (final m in RegExp(r"css\(\s*'([^']+)'").allMatches(code)) {
          for (final selector in _selectors(m[1]!)) {
            if (!selector.trim().startsWith('.$root')) {
              found.add('${f.path} · ${selector.trim()}');
            }
          }
        }
        for (final m in RegExp(
          r"css\.keyframes\(\s*'([^']+)'",
        ).allMatches(code)) {
          if (!m[1]!.startsWith(root)) {
            found.add('${f.path} · @keyframes ${m[1]}');
          }
        }
      }
      _none(found);
    });
  });
}

/// Every Dart file of `lib/`, but the ones Jaspr generates.
List<_File> _files() {
  final lib = Directory('lib');
  return [
    for (final e in lib.listSync(recursive: true))
      if (e is File &&
          e.path.endsWith('.dart') &&
          !e.path.endsWith('.g.dart') &&
          !e.path.endsWith('.options.dart') &&
          !e.path.endsWith('.imports.dart') &&
          !p.split(e.path).contains('generated'))
        (
          path: p.relative(e.path, from: lib.path).replaceAll(r'\', '/'),
          code: e.readAsStringSync(),
        ),
  ];
}

/// The barrel of the container [dir]: the file of [dir] with its name in
/// front, or its only one, if it is a compound barrel.
String? _barrelOf(String dir, Iterable<String> paths) {
  final name = p.posix.basename(dir);
  final inside = [
    for (final path in paths)
      if (p.posix.dirname(path) == dir) p.posix.basename(path),
  ];
  final named = inside.where(
    (f) => f == '$name.dart' || f.startsWith('${name}_'),
  );
  if (named.length == 1) return '$dir/${named.single}';
  return inside.length == 1 ? '$dir/${inside.single}' : null;
}

/// The chain of owners of a file, from the nearest to the sub-layer, or
/// `null` if it belongs neither to a screen nor to `shared/`. **The domain
/// folders count in any structure** (R39), not only in views and components.
List<String>? _ownersOf(String path) {
  final shared = path.startsWith('interface/shared/');
  final m = RegExp(
    r'^interface/(?:layouts/(\w+)/(?:pages/(\w+)/)?|pages/(\w+)/)',
  ).firstMatch(path);
  if (m == null && !shared) return null;
  // `<structure>/<domain>/…/<file>`, from the folder of the owners: what lies
  // between the structure and the file are its domains.
  final root = shared ? 'interface/shared/' : m![0]!;
  final rest = path.substring(root.length).split('/');
  final chain = [
    if (rest.length > 2)
      ...rest
          .sublist(1, rest.length - 1)
          .where((folder) => folder != 'container')
          .toList()
          .reversed,
    if (shared) 'shared',
    for (final owner in [m?[2], m?[1], m?[3]]) ?owner,
  ];
  // The owner does not name itself: the own logic of a page lives in
  // `logic/<page>/`, and its name does not repeat the page.
  return [
    for (var i = 0; i < chain.length; i++)
      if (i == 0 || chain[i] != chain[i - 1]) chain[i],
  ];
}

/// The screen a file belongs to: the path of its layout or its page.
String? _screenOf(String path) =>
    RegExp(r'^interface/(?:pages|layouts)/\w+/').firstMatch(path)?[0];

/// Whether [file] is a normal barrel: it only exports.
bool _isBarrel(_File file) => file.code
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty)
    .every((line) => RegExp(r'^(?:library|export |import |//)').hasMatch(line));

String _pascal(String snake) =>
    snake.split('_').map((w) => w[0].toUpperCase() + w.substring(1)).join();

/// The code without comments or text: of a string, only what it
/// interpolates is left, because a word in a text is not a name.
String _withoutText(String code) => _CodeReader(code).read();

/// **It reads a file and drops what is not code**: the comments and what the
/// strings say. **What a string interpolates is code**, and it may hold another
/// string (`'${a(map['x'])}'`): so it is walked counting the braces, and not
/// with a regular expression. Every line stays in its place.
class _CodeReader {
  _CodeReader(this._source);

  final String _source;
  final StringBuffer _out = StringBuffer();
  int _at = 0;

  /// A string that interpolates nothing: `r'…'`.
  static final RegExp _raw = RegExp('r[\'"]');
  static final RegExp _word = RegExp(r'\w');
  static final RegExp _name = RegExp(r'[A-Za-z_]\w*');

  /// The code, without comments or texts.
  String read() {
    _code(interpolated: false);
    return _out.toString();
  }

  bool get _open => _at < _source.length;

  bool _sees(String text) => _source.startsWith(text, _at);

  /// The code, up to the end or, inside a string, up to the brace that
  /// closes the interpolation.
  void _code({required bool interpolated}) {
    var depth = 0;
    while (_open) {
      final char = _source[_at];
      if (interpolated && depth == 0 && char == '}') {
        return;
      }
      if (_sees('//')) {
        while (_open && _source[_at] != '\n') {
          _at++;
        }
      } else if (_sees('/*')) {
        final end = _source.indexOf('*/', _at + 2);
        _skip(end < 0 ? _source.length : end + 2);
      } else if (char == "'" || char == '"') {
        _text(raw: false);
      } else if (_raw.matchAsPrefix(_source, _at) != null && !_inName) {
        _at++;
        _text(raw: true);
      } else {
        if (char == '{') {
          depth++;
        } else if (char == '}') {
          depth--;
        }
        _out.write(char);
        _at++;
      }
    }
  }

  /// Whether what comes before is part of a name: then the `r` is not the
  /// string's.
  bool get _inName => _at > 0 && _word.hasMatch(_source[_at - 1]);

  /// The string that starts here: only what it interpolates is left.
  void _text({required bool raw}) {
    final quote = _sees(_source[_at] * 3) ? _source[_at] * 3 : _source[_at];
    _at += quote.length;
    while (_open && !_sees(quote)) {
      if (!raw && _sees(r'\')) {
        _skip(_at + 2);
      } else if (!raw && _sees(r'${')) {
        _at += 2;
        _out.write(' ');
        _code(interpolated: true);
        _out.write(' ');
        _at++;
      } else if (!raw && _sees(r'$')) {
        final name = _name.matchAsPrefix(_source, _at + 1);
        _out.write(' ${name?.group(0) ?? ''} ');
        _at = name?.end ?? _at + 1;
      } else {
        _skip(_at + 1);
      }
    }
    _at += quote.length;
  }

  /// It skips up to [end], and keeps the line breaks on the way.
  void _skip(int end) {
    for (; _open && _at < end; _at++) {
      if (_source[_at] == '\n') {
        _out.write('\n');
      }
    }
  }
}

/// Where each top-level name of `lib/` is declared: classes, types,
/// functions and variables.
Map<String, String> _declarations(List<_File> files) => {
  for (final f in files.where((f) => f.path.contains('/')))
    for (final m in RegExp(
      r'^(?:(?:abstract|final|sealed|base|interface|mixin)\s+)*'
      r'(?:class|mixin|enum|typedef|extension type)\s+(\w+)'
      r'|^(?:final|const|var)\s+(?:[\w<>?, ]+\s+)?(\w+)\s*='
      r'|^(?!import|export|part|library|class|enum|typedef)'
      r'[A-Za-z_][\w<>?, ]*\s+(\w+)\s*(?:\(|=>)',
      multiLine: true,
    ).allMatches(f.code))
      (m[1] ?? m[2] ?? m[3])!: f.path,
};

/// Whether [code] declares [name] as a field, a parameter or a variable of
/// its own: then the name is its own, and not the one from outside.
bool _declares(String code, String name) => RegExp(
  '\\bthis\\.$name\\b'
  '|\\b(?:final|const|late|var)\\s+(?:[\\w<>?, ]+\\s+)?$name\\s*[;=]',
).hasMatch(code);

/// The selectors of a rule: split by its commas, but not by the ones inside
/// `:is(…)` or `:not(…)`.
List<String> _selectors(String rule) {
  final out = <String>[];
  var depth = 0;
  var start = 0;
  for (var i = 0; i < rule.length; i++) {
    switch (rule[i]) {
      case '(':
        depth++;
      case ')':
        depth--;
      case ',' when depth == 0:
        out.add(rule.substring(start, i));
        start = i + 1;
    }
  }
  return out..add(rule.substring(start));
}

/// What a service catches: a `catch` and, in a stream, its `handleError:`
/// or its `onError:`.
final RegExp _catches = RegExp(r'\bcatch\s*\(|\b(?:handleError|onError):');

/// **R39: the name of a file is a pure function of its position** (§6.2):
/// from the inside out, the exact name of each domain folder (without
/// `container/`) up to its structure, and at the end the structure and the
/// sub-layer, singular in an element and plural in a barrel. The name of the
/// element may go first, if its domain holds several. `null` if R39 does not
/// measure it here: in the screens and in `shared/`, the owner rule does.
RegExp? _positionOf(String path) {
  final (structure, closing, domains) = switch (path.split('/')) {
    ['core', final sub, final structure, ...final rest, _] => (
      structure,
      sub,
      rest,
    ),
    ['configs', final structure, ...final rest, _] => (
      structure,
      'configs',
      rest,
    ),
    ['interface', 'app', final structure, ...final rest, _] => (
      structure,
      'app',
      rest,
    ),
    _ => (null, null, const <String>[]),
  };
  if (structure == null || closing == null) return null;
  String either(String folder) {
    final one = folder.endsWith('ies')
        ? '${folder.substring(0, folder.length - 3)}y'
        : folder.endsWith('s')
        ? folder.substring(0, folder.length - 1)
        : folder;
    return '(?:${RegExp.escape(folder)}|${RegExp.escape(one)})';
  }

  final chain = [
    for (final folder in domains.reversed)
      if (folder != 'container') RegExp.escape(folder),
  ];
  final closingForms = '(?:${RegExp.escape(closing)}s?|${either(closing)})';
  return RegExp(
    '(?:^|_)${[...chain, either(structure), closingForms].join('_')}\$',
  );
}

/// **What claims to be a piece and is not its file's** (§6.3), in the screens
/// and in `shared/`. If the concept of the file is called like a type, that
/// word is the concept, and does not count.
List<String> _falsePieces(List<_File> files) {
  const types = [
    'page',
    'layout',
    'view',
    'sub_view',
    'part_view',
    'component',
    'logic',
    'dialog',
    'helper',
    'extension',
    'injection',
    'output',
    'text',
  ];
  final found = <String>[];
  for (final f in files) {
    final owners = _ownersOf(f.path);
    if (owners == null || _isBarrel(f)) continue;
    final file = p.posix.basenameWithoutExtension(f.path);
    // The own file of a screen does not repeat its owner: `doc_layout`.
    final ends = [
      for (final skipped in const [0, 1])
        owners.skip(skipped).map((o) => '_$o').join(),
    ];
    final concept = file
        .replaceFirst(
          RegExp('_(?:${types.join('|')})(?:${ends.join('|')})\$'),
          '',
        )
        .split('_');
    final claims = RegExp(
      '(?:${types.where((type) => !concept.contains(type)).map(_pascal).join('|')})'
      '${owners.skip(1).map(_pascal).join()}\$',
    );
    for (final (name, _) in _publicTypes(f)) {
      if (name != _pascal(file) && claims.hasMatch(name)) {
        found.add('${f.path} · $name');
      }
    }
  }
  return found;
}

/// **That [found] is empty**, and if not, with the whole list in the message:
/// when it shows what it found, the test only writes the first 24 of a long
/// list.
void _none(Iterable<Object?> found) {
  final list = [for (final item in found) '$item']..sort();
  expect(list, isEmpty, reason: '${list.length} in all:\n${list.join('\n')}');
}

/// **Only a logic reads an injection** (F11 of Kitsune for Flutter, the same
/// here), **and a helper names no consumer** (F19).
List<String> _injectionsOutside(List<_File> files) => [
  for (final f in files)
    if (f.path.startsWith('interface/') &&
        !f.path.contains('/logic/') &&
        !f.path.contains('/injections/'))
      for (final m in RegExp(
        f.path.contains('/helpers/')
            ? r'\b\w+InjectionShared\b|\b\w+ConsumerRule\b'
            : r'\b\w+InjectionShared\b',
      ).allMatches(f.code))
        '${f.path} · ${m[0]}',
];

/// **An element of `core/` is declared only in `core/`** (§6.3; F18 of Kitsune
/// for Flutter, the same here): outside `core/` and `configs/`, no type
/// carries the suffix of one. If `UsersDataRule` exists, the interface does
/// not declare itself an `AdminDataRule`.
List<String> _coreOutside(List<_File> files) => [
  for (final f in files)
    if (!f.path.startsWith('core/') && !f.path.startsWith('configs/'))
      for (final m in RegExp(
        r'^(?:(?:abstract|final|sealed|base|interface)\s+)*'
        r'(?:class|mixin|enum|typedef|extension type)\s+(\w+)',
        multiLine: true,
      ).allMatches(f.code))
        if (RegExp(
          r'(?:ServiceUse|ServiceRule|DataRule|PolicyRule|ConsumerRule|'
          r'AdapterUse|OriginUse|ResponseRule|Infra)$',
        ).hasMatch(m[1]!))
          '${f.path} · ${m[1]}',
];

/// **What carries the suffix of an element and is not its file's** (§6.3), in
/// `core/` and `configs/`.
List<String> _falseElements(List<_File> files) {
  final suffixes = {
    for (final f in files)
      if (_closingOf(f.path) case (final structure, final closing))
        for (final form in {structure, _singular(structure)})
          '${_pascal(form)}${_pascal(_singular(closing))}',
  };
  final found = <String>[];
  for (final f in files) {
    final position = _closingOf(f.path);
    if (position == null ||
        f.path == 'core/rules/responses/responses_rules.dart') {
      continue;
    }
    final (structure, closing) = position;
    final file = p.posix.basenameWithoutExtension(f.path);
    final main = {
      _pascal(file),
      _pascal(
        file.replaceFirst(
          RegExp('${structure}_${closing}s?\$'),
          '${_singular(structure)}_${_singular(closing)}',
        ),
      ),
    };
    final closed = {
      for (final m in RegExp(
        r'^sealed\s+class\s+(\w+)',
        multiLine: true,
      ).allMatches(f.code))
        m[1]!,
    };
    for (final (name, parents) in _publicTypes(f)) {
      if (!main.contains(name) &&
          suffixes.any(name.endsWith) &&
          !parents.any(closed.contains)) {
        found.add('${f.path} · $name');
      }
    }
  }
  return found;
}

/// **What a part of a service lets out** (§5.2): its name carries `part`
/// before the chain of its domain.
List<String> _loosenedParts(List<_File> files) {
  const services = 'core/uses/services/';
  final found = <String>[];
  for (final part in files.where((f) => f.path.startsWith(services))) {
    final folder = p.posix.dirname(part.path);
    if (folder.length < services.length) continue;
    final chain = folder
        .substring(services.length)
        .split('/')
        .reversed
        .where((name) => name != 'container')
        .join('_');
    if (!part.path.endsWith('_part_${chain}_service_use.dart')) continue;

    if (!folder.endsWith('/container')) {
      found.add('${part.path} · outside a container/');
    }
    for (final (_, parents) in _publicTypes(part)) {
      found.addAll([
        for (final parent in parents)
          if (parent.endsWith('ServiceRule')) '${part.path} · $parent',
      ]);
    }
    for (final f in files.where((f) => p.posix.dirname(f.path) != folder)) {
      for (final m in RegExp(
        r"^(?:import|export|part)\s+'(?!\w+:)([^']+)'",
        multiLine: true,
      ).allMatches(f.code)) {
        final target = p.posix.join(p.posix.dirname(f.path), m[1]);
        if (p.posix.normalize(target) == part.path) {
          found.add('${f.path} · ${part.path}');
        }
      }
      final code = _withoutText(f.code);
      found.addAll([
        for (final (name, _) in _publicTypes(part))
          if (RegExp('\\b$name\\b').hasMatch(code)) '${f.path} · $name',
      ]);
    }
  }
  return found;
}

/// The public types of [file], with what they inherit or implement.
Iterable<(String, Set<String>)> _publicTypes(_File file) => [
  for (final m in RegExp(
    r'^(?:(?:abstract|final|sealed|base|interface|mixin)\s+)*'
    r'(?:class|mixin|enum|typedef|extension type)\s+(?:const\s+)?'
    r'([A-Z]\w*)([^{;]*)',
    multiLine: true,
  ).allMatches(file.code))
    (m[1]!, {for (final n in RegExp(r'\b[A-Z]\w*\b').allMatches(m[2]!)) n[0]!}),
];

/// The structure and the sub-layer (or the layer, in `configs/`) that close the
/// name of a file, or `null` if it belongs neither to `core/` nor `configs/`.
(String, String)? _closingOf(String path) => switch (path.split('/')) {
  ['core', final sub, final structure, ..., _] => (structure, sub),
  ['configs', final structure, ..., _] => (structure, 'configs'),
  _ => null,
};

String _singular(String folder) => folder.endsWith('ies')
    ? '${folder.substring(0, folder.length - 3)}y'
    : folder.endsWith('s')
    ? folder.substring(0, folder.length - 1)
    : folder;

const _formatFolder = 'interface/pages/editor/views/format';
const _shape = '$_formatFolder/shape/shape_sub_view_format_editor.dart';
const List<_File> _format = [
  (
    path: '$_formatFolder/format_view_editor.dart',
    code:
        'class FormatViewEditor extends StatelessComponent {\n'
        '  @override\n'
        '  Component build(BuildContext context) => TextSubViewFormatEditor();\n'
        '  Component _barPartViewFormatEditor(\n'
        '    BuildContext context,\n'
        '  ) => ShapeSubViewFormatEditor();\n'
        '  void _tap() => ShapeSubViewFormatEditor();\n'
        '}\n'
        'Component _a() => TextSubViewFormatEditor();\n'
        'Component _b() => ShapeSubViewFormatEditor();\n'
        'Component _r() => rowPartViewTextFormatEditor();\n'
        'Component _bodySubViewFormatEditor() => ShapeSubViewFormatEditor();\n'
        'class ArgsFormatEditor {\n'
        '  Component get _x => TextSubViewFormatEditor();\n'
        '}\n'
        'final _panels = {0: () => ShapeSubViewFormatEditor()};',
  ),
  (
    path: '$_formatFolder/text/text_sub_view_format_editor.dart',
    code:
        'class TextSubViewFormatEditor extends StatelessComponent {}\n'
        'class MarksSubViewTextFormatEditor extends StatelessComponent {\n'
        '  static const List<(int, String)> gap = [];\n'
        '  static const double inner = 1;\n'
        '  @css\n'
        '  static List<StyleRule> get styles => [];\n'
        '  static Future<void>\n'
        '      later() async {}\n'
        '  static void open() => show(MarksSubViewTextFormatEditor._());\n'
        '}\n'
        'class _Gap {\n'
        '  static const double size = 1;\n'
        '}\n'
        'class RulerSubViewTextFormatEditor extends StatelessComponent {}\n'
        '@client\n'
        'class ButtonSubViewTextFormatEditor extends StatelessComponent {}\n'
        'Component _c() => MarksSubViewTextFormatEditor(gap: _Gap.size);\n'
        'Component rowPartViewTextFormatEditor() => div([]);',
  ),
  (
    path: _shape,
    code:
        'class ShapeSubViewFormatEditor extends StatelessComponent {}\n'
        'Component _d() => TextSubViewFormatEditor();\n'
        'final gap = MarksSubViewTextFormatEditor.gap;\n'
        'void _f() => MarksSubViewTextFormatEditor.open();',
  ),
  (
    path: 'interface/pages/editor/editor_page.dart',
    code: 'Component _e() => FormatViewEditor();',
  ),
];

/// **Nothing goes sideways** (F14 of Kitsune for Flutter, the same here): a
/// public piece of a scope of a view —the folder of a sub-view, or its file in
/// the `container/` of the view— is used only by that scope and the file of
/// its view. And in that file the view composes, not one of its sub-views; a
/// part, not even the view.
List<String> _sideways(List<_File> files) {
  final views = _viewFiles(files);
  final found = <String>[];
  for (final f in files) {
    final place = _placeOf(f.path, views.keys.toSet());
    if (place == null || _isBarrel(f)) continue;
    final names = _shownNames(f);
    for (final other in files) {
      if (_placeOf(other.path, views.keys.toSet())?.scope == place.scope ||
          _isBarrel(other)) {
        continue;
      }
      final code = _withoutText(other.code);
      final view = other.path == views[place.view];
      for (final name in names) {
        for (final use in RegExp('\\b$name\\b').allMatches(code)) {
          if (!view) {
            found.add('${other.path} · $name');
            break;
          }
          final owner = _ownerAt(code, use.start);
          if (name.contains('PartView') || _leveled.hasMatch(owner)) {
            found.add(
              owner.isEmpty
                  ? '${other.path} · $name'
                  : '${other.path} · $owner · $name',
            );
          }
        }
      }
    }
  }
  return found;
}

final _leveled = RegExp('SubView|PartView');

/// What a piece returns: a `Component`, also a nullable one, or a list of them.
const _pieceReturn = r'(?:(?:List|Iterable)<Component\??>\??|Component\??)';

/// **Who contains the position [at] of [code]**: the last piece declared
/// before. A function returning a piece, at the start of a line, is itself. In
/// a class that is a component, the method returning a piece and carrying a
/// level, if it is the last member before; if not —`build`, a field, another
/// method—, the class. The state counts as its component. **What is declared
/// without being a piece** —a data class, a `typedef`, a registry— belongs to
/// the view: `''`.
String _ownerAt(String code, int at) {
  final before = code.substring(0, at);
  final top = RegExp(
    r'^(?!(?:import|export|part|library)\b)[A-Za-z_].*$',
    multiLine: true,
  ).allMatches(before).lastOrNull;
  if (top == null) return '';
  final head = top[0]!;
  final function = RegExp('^$_pieceReturn\\s+(\\w+)\\s*[(<]').firstMatch(head);
  if (function != null) return function[1]!;
  final type = RegExp(
    r'^(?:(?:abstract|final|base|sealed)\s+)*class\s+(\w+)(?:<[^{]*?>)?'
    r'\s+extends\s+(\w+)',
  ).firstMatch(head);
  if (type == null || !(type[2]!.endsWith('Component') || type[2] == 'State')) {
    return '';
  }
  final member = RegExp(
    r'^  (?![}\])/@])\S.*$',
    multiLine: true,
  ).allMatches(before.substring(top.end)).lastOrNull;
  final method = member == null
      ? null
      : RegExp('^  (?:static\\s+)?$_pieceReturn\\s+(?:get\\s+)?(\\w+)\\s*[(<=]')
            .firstMatch(member[0]!);
  if (method != null && _leveled.hasMatch(method[1]!)) return method[1]!;
  return type[1]!.replaceFirst(RegExp(r'State$'), '');
}

/// **A view that only another view builds is a scope of that other view, or a
/// destination the page places** (F8 of Kitsune for Flutter, the same here).
/// Who builds it is counted across all of `lib/`, pages and layouts included,
/// by its name or a named constructor it declares; a static member, a type or
/// a `with` do not build it. If it is a single file, and it belongs to another
/// view, it fails.
List<String> _builtByOne(List<_File> files) {
  final found = <String>[];
  for (final f in files.where(_isOfView)) {
    if (!f.path.contains('/views/') ||
        !_viewFile.hasMatch(p.posix.basename(f.path)) ||
        _isBarrel(f)) {
      continue;
    }
    for (final type in RegExp(
      r'^(?:(?:abstract|final|base|sealed)\s+)*class\s+([A-Z]\w*)(?:<[^{]*?>)?'
      r'\s+extends\s+(\w+)',
      multiLine: true,
    ).allMatches(f.code)) {
      final name = type[1]!;
      if (!type[2]!.endsWith('Component') ||
          _leveled.hasMatch(name) ||
          !RegExp(r'View(?![a-z])').hasMatch(name)) {
        continue;
      }
      final named = {
        for (final m in RegExp(
          '^\\s*(?:const\\s+|factory\\s+)?$name\\.(\\w+)\\s*\\(',
          multiLine: true,
        ).allMatches(f.code))
          m[1]!,
      };
      final built = RegExp(
        '\\b$name'
        '${named.isEmpty ? '' : '(?:\\.(?:${named.join('|')}))?'}'
        '\\s*\\(',
      );
      final builders = [
        for (final other in files)
          if (other.path != f.path &&
              !_isBarrel(other) &&
              built.hasMatch(_withoutText(other.code)))
            other.path,
      ];
      if (builders.length != 1) continue;
      final builder = builders.single;
      final inViews =
          builder.contains('/views/') || builder.contains('/dialogs/');
      final ownScope =
          !_viewFile.hasMatch(p.posix.basename(builder)) &&
          builder.startsWith('${p.posix.dirname(f.path)}/');
      if (inViews && !ownScope) {
        found.add(
          '$builder · $name · a sub-view of whoever places it, or the page places it',
        );
      }
    }
  }
  return found;
}

/// **Nothing is mixed in** (F16 of Kitsune for Flutter, the same here): no
/// `mixin` is declared in `views/` or `dialogs/`.
List<String> _mixins(List<_File> files) => [
  for (final f in files.where(_isOfView))
    for (final m in RegExp(
      r'^(?:base\s+)?mixin\s+(\w+)',
      multiLine: true,
    ).allMatches(f.code))
      '${f.path} · ${m[1]}',
];

const _editor = 'interface/pages/editor';
const _explorer = '$_editor/views/explorer/explorer_view_editor.dart';
const List<_File> _built = [
  (
    path: '$_editor/views/header/header_view_editor.dart',
    code: 'class HeaderViewEditor extends StatelessComponent {}',
  ),
  (
    path: '$_editor/views/browser/browser_view_editor.dart',
    code:
        'class BrowserViewEditor extends StatelessComponent {\n'
        '  static void openPage() {}\n'
        '}',
  ),
  (
    path: '$_editor/views/card/card_view_editor.dart',
    code:
        'class CardViewEditor extends StatelessComponent {\n'
        '  const CardViewEditor.small();\n'
        '}',
  ),
  (
    path: _explorer,
    code:
        'class ExplorerViewEditor extends StatelessComponent {}\n'
        'Component _a() => HeaderViewEditor();\n'
        'void _b() => BrowserViewEditor.openPage();\n'
        'Component _c() => CardViewEditor.small();\n'
        'class _D extends State<X> with NodeMenuViewEditor<X> {}',
  ),
  (
    path: '$_editor/views/node_menu/node_menu_view_editor.dart',
    code:
        'mixin NodeMenuViewEditor<T extends StatefulComponent> on State<T> {}',
  ),
  (
    path: '$_editor/editor_page.dart',
    code:
        'Component _e() => BrowserViewEditor();\n'
        'Component _f() => CardViewEditor();\n'
        'Component _g() => ExplorerViewEditor();',
  ),
];

/// **A public piece of a view is used by another file** (F15): one used only
/// by its own is private. A test naming it does not make it public. A
/// `@client` piece is public because Jaspr names it from what it generates.
List<String> _hidden(List<_File> files) => [
  for (final f in files.where(_isOfView))
    if (!_isBarrel(f))
      for (final name in _shownNames(f))
        if (_isPiece(f, name) &&
            !RegExp(
              '@client\\s+(?:(?:abstract|final|base)\\s+)*class\\s+$name\\b',
            ).hasMatch(f.code) &&
            !files.any(
              (other) =>
                  other != f &&
                  RegExp('\\b$name\\b').hasMatch(_withoutText(other.code)),
            ))
          '${f.path} · $name',
];

/// **A piece of a view has no public static members, except its entry**
/// (F15): what others use is a helper, or the logic's; what only it uses,
/// private. Its entry is what builds the piece itself. Its `@css` styles do
/// not count: Jaspr gathers them.
List<String> _statics(List<_File> files) {
  final found = <String>[];
  for (final f in files.where(_isOfView)) {
    for (final type in RegExp(
      r'^(?:(?:abstract|final|base|sealed)\s+)*class\s+([A-Z]\w*)',
      multiLine: true,
    ).allMatches(f.code)) {
      final piece = type[1]!;
      if (!_isPiece(f, piece)) continue;
      final body = _memberAt(f.code, type.start);
      for (final m in RegExp(
        r'^\s*static\s+(?:(?:const|final|late)\s+)*(?:[\w<>?,.() ]+?\s+)?'
        r'([a-z]\w*)\s*(?:=|;|\(|<|=>)',
        multiLine: true,
      ).allMatches(body)) {
        final styles = RegExp(r'@css\s*$').hasMatch(body.substring(0, m.start));
        final entry = RegExp('\\b$piece(?:\\.\\w+)?\\s*[(<]')
            .hasMatch(_memberAt(body, m.start));
        if (!styles && !entry) found.add('${f.path} · $piece.${m[1]}');
      }
    }
  }
  return found;
}

bool _isOfView(_File f) =>
    f.path.startsWith('interface/') &&
    (f.path.contains('/views/') || f.path.contains('/dialogs/'));

/// The file of a view or of a dialog, by its level; one of a sub-view or of
/// a part, not.
final _viewFile = RegExp(
  r'^(?!.*_(?:sub|part)_view_)\w+_(?:view|dialog)_\w+\.dart$',
);

Map<String, String> _viewFiles(List<_File> files) => {
  for (final f in files.where(_isOfView))
    if (_viewFile.hasMatch(p.posix.basename(f.path)))
      p.posix.dirname(f.path): f.path,
};

/// **The view and the scope of a file of a sub-view**: the view is the
/// nearest folder with the file of a view; the scope, the folder hanging from
/// it or, in its `container/`, the file itself.
({String view, String scope})? _placeOf(String path, Set<String> views) {
  if (_viewFile.hasMatch(p.posix.basename(path))) return null;
  var folder = p.posix.dirname(path);
  while (folder.contains('/views/') || folder.contains('/dialogs/')) {
    if (views.contains(folder)) {
      final rest = path.substring(folder.length + 1).split('/');
      return (
        view: folder,
        scope: rest.length == 1 || rest.first == 'container'
            ? path
            : '$folder/${rest.first}',
      );
    }
    folder = p.posix.dirname(folder);
  }
  return null;
}

/// What a file of a view names: its public types, the functions that return a
/// piece and the loose ones that carry their level, even if they return
/// something else (F17).
Set<String> _shownNames(_File f) => {
  for (final (name, _) in _publicTypes(f)) name,
  for (final m in RegExp(
    r'^(?:(?:List|Iterable)<Component\??>|Component)\??\s+([a-z]\w*)\s*[(<]',
    multiLine: true,
  ).allMatches(f.code))
    m[1]!,
  for (final (name, _) in _looseNames(f))
    if (RegExp('SubView|PartView').hasMatch(name)) name,
};

/// **What a view declares loose and public is a piece or an entry** (F17 of
/// Kitsune for Flutter, the same here): a function returning a piece, one that
/// carries its level in its name even if it returns something else, or the
/// entry of a dialog, which opens it by building a piece of its file. The rest
/// has its place outside: a calculation, in a helper; what reads the logic, in
/// it; what places pieces in another's list, in whoever composes; and what
/// only its file uses, private. What it declares is measured, not who uses it.
/// Its `@css` styles do not count: Jaspr gathers them.
List<String> _loose(List<_File> files) => [
  for (final f in files.where(_isOfView))
    if (!_isBarrel(f))
      for (final (name, start) in _looseNames(f))
        if (!_shownNames(f).contains(name) &&
            !RegExp(r'@css\s*$').hasMatch(
              f.code.substring(0, f.code.lastIndexOf('\n', start) + 1),
            ) &&
            !(f.path.contains('/dialogs/') &&
                _componentsOf(f).any(
                  (piece) =>
                      RegExp('\\b$piece(?:\\.\\w+)?\\s*[(<]')
                          .hasMatch(_memberAt(f.code, start)),
                )))
          '${f.path} · $name',
];

/// **What [f] declares loose and public**, outside a type: its functions, its
/// getters and its variables, with where its name starts. Each line starting
/// at the first column that does not open a type, a directive or a comment is
/// read: the name is the last one before the first `(`, `=` or `;`, without
/// its generics.
List<(String, int)> _looseNames(_File f) => [
  for (final line in RegExp(
    r'^(?![\s/@})\]]|(?:import|export|part|library|class|mixin|extension|'
    r'enum|typedef|abstract|sealed|base|interface)\b|final\s+class\b).+$',
    multiLine: true,
  ).allMatches(f.code))
    if (RegExp(r'([A-Za-z_$][\w$]*)\s*(?:<[^()=;]*>)?\s*$')
            .firstMatch(line[0]!.split(RegExp(r'[(=;]')).first)
        case final name?
        when RegExp(r'^[a-z]').hasMatch(name[1]!) &&
            line[0]!.contains(RegExp(r'[(=;]')))
      (name[1]!, line.start + name.start),
];

/// The classes of [f] that are a piece, by their superclass.
Set<String> _componentsOf(_File f) => {
  for (final m in RegExp(
    r'class\s+(\w+)[^{]*?\bextends\s+(\w+)',
  ).allMatches(f.code))
    if (m[2]!.endsWith('Component')) m[1]!,
};

bool _isPiece(_File f, String name) =>
    name.contains('View') ||
    name.startsWith(RegExp('[a-z]')) ||
    _publicTypes(f).any(
      (type) => type.$1 == name && type.$2.any((n) => n.endsWith('Component')),
    );

/// The member starting at [start], up to its `;` or the `}` of its body.
String _memberAt(String code, int start) {
  final head = code.substring(start);
  final arrow = head.indexOf('=>');
  final brace = head.indexOf('{');
  final block = brace >= 0 && (arrow < 0 || brace < arrow);
  var depth = 0;
  for (var at = start; at < code.length; at++) {
    final char = code[at];
    if ('([{'.contains(char)) {
      depth++;
    } else if (')]}'.contains(char)) {
      depth--;
    }
    if (depth == 0 && (char == ';' || block && char == '}')) {
      return code.substring(start, at + 1);
    }
  }
  return code.substring(start);
}
