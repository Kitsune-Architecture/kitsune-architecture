import 'package:jaspr_riverpod/jaspr_riverpod.dart';

/// Whether the sidebar is open on a narrow screen. Two pieces share it: the
/// button of the top bar opens it, and the sidebar closes when the reader
/// clicks out of it.
class MenuLogicDocs extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void close() => state = false;
}

/// Written by hand: the generator of Riverpod cannot run with Jaspr 0.23
/// (the Jaspr tutorial, *Where the state lives*).
final menuLogicDocsProvider = NotifierProvider<MenuLogicDocs, bool>(
  MenuLogicDocs.new,
);
