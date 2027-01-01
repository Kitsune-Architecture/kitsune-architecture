import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// The button that copies a block of code. It only exists in a browser that
/// can write to the clipboard: without it, there is nothing to press.
@client
class CopyComponentShared extends StatefulComponent {
  const CopyComponentShared({
    required this.text,
    required this.copy,
    required this.copied,
    super.key,
  });

  /// What it copies.
  final String text;

  /// What it says, before and after copying.
  final String copy;
  final String copied;

  @override
  State<CopyComponentShared> createState() => _CopyComponentSharedState();
}

class _CopyComponentSharedState extends State<CopyComponentShared> {
  bool _done = false;

  // The clipboard is only there in a secure context (https, localhost).
  bool get _canCopy => kIsWeb && web.window.isSecureContext;

  Future<void> _onCopy() async {
    await web.window.navigator.clipboard.writeText(component.text).toDart;
    setState(() => _done = true);
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _done = false);
    });
  }

  @override
  Component build(BuildContext context) {
    if (!_canCopy) return const .empty();
    return button(
      type: ButtonType.button,
      classes: 'copy-component-shared',
      onClick: _onCopy,
      [.text(_done ? component.copied : component.copy)],
    );
  }
}
