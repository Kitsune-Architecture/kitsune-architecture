// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pages_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$notesRoute, $noteDetailRoute];

RouteBase get $notesRoute => GoRouteData.$route(
  path: '/notes',
  name: 'notes',
  factory: $NotesRoute._fromState,
);

mixin $NotesRoute on GoRouteData {
  static NotesRoute _fromState(GoRouterState state) => const NotesRoute();

  @override
  String get location => GoRouteData.$location('/notes');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $noteDetailRoute => GoRouteData.$route(
  path: '/note/detail',
  name: 'note_detail',
  factory: $NoteDetailRoute._fromState,
);

mixin $NoteDetailRoute on GoRouteData {
  static NoteDetailRoute _fromState(GoRouterState state) => NoteDetailRoute(
    noteId: _$convertMapValue(
      'note-id',
      state.uri.queryParameters,
      int.tryParse,
    ),
  );

  NoteDetailRoute get _self => this as NoteDetailRoute;

  @override
  String get location => GoRouteData.$location(
    '/note/detail',
    queryParams: {
      if (_self.noteId != null) 'note-id': _self.noteId!.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

T? _$convertMapValue<T>(
  String key,
  Map<String, String> map,
  T? Function(String) converter,
) {
  final value = map[key];
  return value == null ? null : converter(value);
}
