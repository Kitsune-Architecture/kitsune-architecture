import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:kitsune_site/configs/configs.dart';
import 'package:kitsune_site/interface/shared/shared_interface.dart';
import 'package:universal_web/web.dart' as web;

/// One of the forms of the same project: an app, a server, a terminal.
class FormWelcomeHomeDocs {
  const FormWelcomeHomeDocs({
    required this.name,
    required this.folders,
    required this.text,
  });

  @decoder
  factory FormWelcomeHomeDocs.fromJson(Map<String, Object?> json) =>
      FormWelcomeHomeDocs(
        name: json['name']! as String,
        folders: [for (final f in json['folders']! as List) f as String],
        text: json['text']! as String,
      );

  final String name;

  /// What the team puts in `interface/`, beside `injections/`.
  final List<String> folders;

  /// With `*bold*` and `` `code` `` marks.
  final String text;

  @encoder
  Map<String, Object?> toJson() => {
    'name': name,
    'folders': folders,
    'text': text,
  };
}

/// What is fixed and what the team adds (§2.2.2): the boxes of a project,
/// where only the ones of `interface/` change from one form to another. A
/// tab for each form, one after another by themselves while they are on
/// screen. Without the browser's code the first one is drawn, and what each
/// one puts is told in order.
@client
class FormsWelcomeViewHomeDocs extends StatefulComponent {
  const FormsWelcomeViewHomeDocs({
    required this.title,
    required this.forms,
    required this.fixedTitle,
    required this.fixedText,
    required this.teamTitle,
    required this.teamText,
    required this.rules,
    super.key,
  });

  /// The name of the tabs together, for a screen reader.
  final String title;
  final List<FormWelcomeHomeDocs> forms;

  /// The two kinds of line of the drawing, and what each one is.
  final String fixedTitle;
  final String fixedText;
  final String teamTitle;
  final String teamText;

  /// What every box follows, with marks.
  final String rules;

  @override
  State<FormsWelcomeViewHomeDocs> createState() =>
      _FormsWelcomeViewHomeDocsState();

  @css
  static List<StyleRule> get styles => [
    css('.forms-welcome-view-home-docs').styles(
      raw: {
        'display': 'grid',
        'grid-template-columns': 'minmax(0, 1.5fr) minmax(0, 1fr)',
        'gap': '1.5rem',
        'align-items': 'start',
      },
    ),
    css('.forms-welcome-view-home-docs__tabs').styles(
      raw: {
        'display': 'flex',
        'flex-wrap': 'wrap',
        'gap': '0.4rem',
        'margin-bottom': '1rem',
      },
    ),
    css('.forms-welcome-view-home-docs__project').styles(
      raw: {
        'display': 'grid',
        'grid-template-columns':
            'minmax(0, 1fr) minmax(0, 1.7fr) minmax(0, 1.1fr)',
        'gap': '0.7rem',
      },
    ),
    css('.forms-welcome-view-home-docs__box').styles(
      raw: {
        'box-sizing': 'border-box',
        'padding': '0.4rem 0.5rem',
        'border':
            '2px solid color-mix(in srgb, ${StylesConstantConfig.accent} 50%, ${StylesConstantConfig.line})',
        'border-radius': '12px',
        'background':
            'color-mix(in srgb, ${StylesConstantConfig.accent} 5%, ${StylesConstantConfig.bg})',
        'color': StylesConstantConfig.accent,
        'font': '600 0.76rem/1.35 ${StylesConstantConfig.mono}',
        'overflow-wrap': 'anywhere',
      },
    ),
    css('.forms-welcome-view-home-docs__box--team').styles(
      raw: {
        'border-style': 'dashed',
        'border-color':
            'color-mix(in srgb, ${StylesConstantConfig.important} 60%, ${StylesConstantConfig.line})',
        'background': StylesConstantConfig.bg,
        'color': StylesConstantConfig.important,
      },
    ),
    css('.forms-welcome-view-home-docs__box--area').styles(
      raw: {
        'padding': '0.6rem',
        'border-radius': '18px',
        'font-size': '0.86rem',
      },
    ),
    css(
      '.forms-welcome-view-home-docs__inside',
    ).styles(raw: {'display': 'grid', 'gap': '0.4rem', 'margin-top': '0.4rem'}),
    css('.forms-welcome-view-home-docs__row').styles(
      raw: {
        'display': 'flex',
        'flex-wrap': 'wrap',
        'gap': '0.3rem',
        'margin-top': '0.4rem',
      },
    ),
    css('.forms-welcome-view-home-docs__row .forms-welcome-view-home-docs__box')
        .styles(
          raw: {
            'padding': '0.15rem 0.4rem',
            'border-width': '1px',
            'border-radius': '8px',
            'background': StylesConstantConfig.bg,
          },
        ),
    css(
      '.forms-welcome-view-home-docs__row '
      '.forms-welcome-view-home-docs__box .forms-welcome-view-home-docs__box',
    ).styles(
      raw: {
        'display': 'inline-block',
        'margin-left': '0.3rem',
        'padding': '0 0.3rem',
      },
    ),
    css(
      '.forms-welcome-view-home-docs.is-live '
      '.forms-welcome-view-home-docs__box--new',
    ).styles(
      raw: {
        'animation': 'forms-welcome-view-home-docs__come 0.45s ease both',
        'animation-delay': 'calc(var(--order) * 0.09s)',
      },
    ),
    css('.forms-welcome-view-home-docs__says').styles(
      raw: {
        'min-height': '3.3em',
        'margin-top': '0.9rem',
        'color': StylesConstantConfig.fgSoft,
      },
    ),
    css('.forms-welcome-view-home-docs__says p')
        .styles(raw: {'margin': '0 0 0.4rem'}),
    css('.forms-welcome-view-home-docs__card').styles(
      raw: {
        'padding': '1.1rem 1.25rem',
        'border': '1px solid ${StylesConstantConfig.line}',
        'border-radius': '20px',
        'background': StylesConstantConfig.bg,
        'box-shadow': '0 10px 30px rgb(0 0 0 / 0.06)',
      },
    ),
    css('.forms-welcome-view-home-docs__card h3').styles(
      raw: {'display': 'flex', 'align-items': 'center', 'gap': '0.5rem'},
    ),
    css(
      '.forms-welcome-view-home-docs__card p',
    ).styles(raw: {'margin': '0 0 1rem', 'color': StylesConstantConfig.fgSoft}),
    css('.forms-welcome-view-home-docs__card p:last-child').styles(
      raw: {
        'margin': '0',
        'padding-top': '1rem',
        'border-top': '1px solid ${StylesConstantConfig.line}',
      },
    ),
    css('.forms-welcome-view-home-docs__line').styles(
      raw: {
        'flex': 'none',
        'box-sizing': 'border-box',
        'width': '1.5rem',
        'height': '1.1rem',
        'border': '2px solid ${StylesConstantConfig.accent}',
        'border-radius': '6px',
      },
    ),
    css('.forms-welcome-view-home-docs__line--team').styles(
      raw: {
        'border-style': 'dashed',
        'border-color': StylesConstantConfig.important,
      },
    ),
    css.keyframes('forms-welcome-view-home-docs__come', {
      'from': Styles(raw: {'opacity': '0', 'transform': 'translateY(8px)'}),
      'to': Styles(raw: {'opacity': '1', 'transform': 'none'}),
    }),
    css.media(MediaQuery.raw(StylesConstantConfig.narrow), [
      css('.forms-welcome-view-home-docs')
          .styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
    ]),
    css.media(MediaQuery.raw(StylesConstantConfig.phone), [
      css('.forms-welcome-view-home-docs__project')
          .styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
      // The room of the form with more boxes, so the page does not jump when
      // it changes.
      css('.forms-welcome-view-home-docs__box--changes')
          .styles(raw: {'min-height': '12.5rem'}),
    ]),
    css.media(MediaQuery.raw(StylesConstantConfig.stillMotion), [
      css('.forms-welcome-view-home-docs *').styles(
        raw: {'animation': 'none !important', 'transition': 'none !important'},
      ),
    ]),
  ];
}

class _FormsWelcomeViewHomeDocsState extends State<FormsWelcomeViewHomeDocs> {
  /// The form shown, from 1.
  int _current = 1;

  void _show(int form, {bool focus = false}) {
    setState(() => _current = form);
    if (!focus) return;
    context.binding.addPostFrameCallback(() {
      (web.document.getElementById('forms-tab-$form') as web.HTMLElement?)
          ?.focus();
    });
  }

  /// The arrows move from tab to tab, and from the last one to the first.
  void _onKey(web.Event event) {
    final step = switch ((event as web.KeyboardEvent).key) {
      'ArrowRight' || 'ArrowDown' => 1,
      'ArrowLeft' || 'ArrowUp' => -1,
      _ => 0,
    };
    if (step == 0) return;
    event.preventDefault();
    final count = component.forms.length;
    _show((_current - 1 + step + count) % count + 1, focus: true);
  }

  Duration _beat() {
    _show(_current % component.forms.length + 1);
    return const Duration(milliseconds: 3800);
  }

  static const _name = 'forms-welcome-view-home-docs';

  /// A box: its folder and, after it, what it holds. With [team], one the
  /// team adds.
  Component _box(
    String folder, {
    bool team = false,
    String? role,
    List<Component> inside = const [],
  }) => div(
    classes: [
      '${_name}__box',
      if (team) '${_name}__box--team',
      if (role != null) '${_name}__box--$role',
    ].join(' '),
    [.text(folder), ...inside],
  );

  Component _inside(List<Component> boxes) =>
      div(classes: '${_name}__inside', boxes);

  Component _row(List<Component> boxes) => div(classes: '${_name}__row', boxes);

  Component _projectPartView(FormWelcomeHomeDocs form) {
    final tasks = [_box('tasks/', team: true)];
    return div(classes: '${_name}__project', [
      _box(
        'configs/',
        role: 'area',
        inside: [
          _inside([
            _box('constants/', team: true),
            _box('environments/', team: true),
          ]),
        ],
      ),
      _box(
        'core/',
        role: 'area',
        inside: [
          _inside([
            _box(
              'rules/',
              inside: [
                _row([
                  _box('consumers/'),
                  _box('data/'),
                  _box('policies/'),
                  _box('responses/'),
                  _box('services/', inside: tasks),
                ]),
              ],
            ),
            _box(
              'uses/',
              inside: [
                _row([
                  _box('adapters/'),
                  _box('origins/'),
                  _box('services/', inside: tasks),
                ]),
              ],
            ),
            _box(
              'infra/',
              inside: [
                _row([_box('database/', team: true)]),
              ],
            ),
          ]),
        ],
      ),
      div(
        classes:
            '${_name}__box ${_name}__box--area '
            '${_name}__box--changes',
        [
          .text('interface/'),
          _inside([
            _box('injections/'),
            for (final (i, folder) in form.folders.indexed)
              div(
                // A new element for each form, so that it comes in again.
                key: ValueKey('${form.name} $folder'),
                classes:
                    '${_name}__box ${_name}__box--team '
                    '${_name}__box--new',
                styles: Styles(raw: {'--order': '$i'}),
                [.text(folder)],
              ),
          ]),
        ],
      ),
    ]);
  }

  @override
  Component build(BuildContext context) {
    // Without the browser's code what each form puts is told, in order.
    const live = kIsWeb;
    final forms = component.forms;
    return AutoplayComponentShared(
      tag: 'div',
      classes: '$_name${live ? ' is-live' : ''}',
      beat: _beat,
      first: const Duration(milliseconds: 2600),
      children: [
        div([
          div(
            classes: '${_name}__tabs',
            attributes: {'role': 'tablist', 'aria-label': component.title},
            events: {'keydown': _onKey},
            [
              for (final (i, f) in forms.indexed)
                TabComponentShared(
                  id: 'forms-tab-${i + 1}',
                  controls: 'forms-panel-${i + 1}',
                  on: i + 1 == _current,
                  onPressed: () => _show(i + 1),
                  children: [.text(f.name)],
                ),
            ],
          ),
          _projectPartView(forms[_current - 1]),
          div(classes: '${_name}__says', [
            for (final (i, f) in forms.indexed)
              div(
                id: 'forms-panel-${i + 1}',
                attributes: {
                  'role': 'tabpanel',
                  'aria-labelledby': 'forms-tab-${i + 1}',
                  if (live && i + 1 != _current) 'hidden': '',
                },
                [
                  p([RichComponentShared(f.text)]),
                ],
              ),
          ]),
        ]),
        div(classes: '${_name}__card', [
          h3([
            span(classes: '${_name}__line', []),
            .text(component.fixedTitle),
          ]),
          p([RichComponentShared(component.fixedText)]),
          h3([
            span(classes: '${_name}__line ${_name}__line--team', []),
            .text(component.teamTitle),
          ]),
          p([RichComponentShared(component.teamText)]),
          p([RichComponentShared(component.rules)]),
        ]),
      ],
    );
  }
}
