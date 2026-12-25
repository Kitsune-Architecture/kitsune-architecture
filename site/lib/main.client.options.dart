// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/sidebar/container/panel_sub_view_sidebar_doc_docs.dart'
    deferred as _panel_sub_view_sidebar_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/toc/container/entries_sub_view_toc_doc_docs.dart'
    deferred as _entries_sub_view_toc_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/board_sub_view_welcome_home_docs.dart'
    deferred as _board_sub_view_welcome_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/levels_sub_view_welcome_home_docs.dart'
    deferred as _levels_sub_view_welcome_home_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/language_menu_sub_view_top_bar_docs.dart'
    deferred as _language_menu_sub_view_top_bar_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/menu_sub_view_top_bar_docs.dart'
    deferred as _menu_sub_view_top_bar_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/search_sub_view_top_bar_docs.dart'
    deferred as _search_sub_view_top_bar_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/version_menu_sub_view_top_bar_docs.dart'
    deferred as _version_menu_sub_view_top_bar_docs;
import 'package:kitsune_site/interface/shared/components/copy/copy_component_shared.dart'
    deferred as _copy_component_shared;
import 'package:kitsune_site/interface/shared/components/journey_map/journey_map_component_shared.dart'
    deferred as _journey_map_component_shared;

/// Default [ClientOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.client.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultClientOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ClientOptions get defaultClientOptions => ClientOptions(
  clients: {
    'panel_sub_view_sidebar_doc_docs': ClientLoader(
      (p) => _panel_sub_view_sidebar_doc_docs.PanelSubViewSidebarDocDocs(
        groups: (p['groups'] as List<Object?>)
            .map(
              (i) =>
                  _panel_sub_view_sidebar_doc_docs.GroupSidebarDocDocs.fromJson(
                    i as Map<String, Object?>,
                  ),
            )
            .toList(),
      ),
      loader: _panel_sub_view_sidebar_doc_docs.loadLibrary,
    ),
    'entries_sub_view_toc_doc_docs': ClientLoader(
      (p) => _entries_sub_view_toc_doc_docs.EntriesSubViewTocDocDocs(
        title: p['title'] as String,
        entries: (p['entries'] as List<Object?>)
            .map(
              (i) => _entries_sub_view_toc_doc_docs.EntryTocDocDocs.fromJson(
                i as Map<String, Object?>,
              ),
            )
            .toList(),
      ),
      loader: _entries_sub_view_toc_doc_docs.loadLibrary,
    ),
    'board_sub_view_welcome_home_docs': ClientLoader(
      (p) => _board_sub_view_welcome_home_docs.BoardSubViewWelcomeHomeDocs(
        toggle: p['toggle'] as String,
        messy: p['messy'] as String,
        tidy: p['tidy'] as String,
        messyCaption: p['messyCaption'] as String,
        tidyCaption: p['tidyCaption'] as String,
        columns: (p['columns'] as List<Object?>)
            .map(
              (i) =>
                  _board_sub_view_welcome_home_docs
                      .ColumnBoardWelcomeHomeDocs.fromJson(
                    i as Map<String, Object?>,
                  ),
            )
            .toList(),
      ),
      loader: _board_sub_view_welcome_home_docs.loadLibrary,
    ),
    'levels_sub_view_welcome_home_docs': ClientLoader(
      (p) => _levels_sub_view_welcome_home_docs.LevelsSubViewWelcomeHomeDocs(
        title: p['title'] as String,
        levels: (p['levels'] as List<Object?>)
            .map(
              (i) => _levels_sub_view_welcome_home_docs
                  .LevelWelcomeHomeDocs.fromJson(i as Map<String, Object?>),
            )
            .toList(),
        door: p['door'] as String,
      ),
      loader: _levels_sub_view_welcome_home_docs.loadLibrary,
    ),
    'language_menu_sub_view_top_bar_docs': ClientLoader(
      (p) => _language_menu_sub_view_top_bar_docs.LanguageMenuSubViewTopBarDocs(
        label: p['label'] as String,
        title: p['title'] as String,
        links: (p['links'] as List<Object?>)
            .map(
              (i) => _language_menu_sub_view_top_bar_docs
                  .LinkLanguageTopBarDocs.fromJson(i as Map<String, Object?>),
            )
            .toList(),
      ),
      loader: _language_menu_sub_view_top_bar_docs.loadLibrary,
    ),
    'menu_sub_view_top_bar_docs': ClientLoader(
      (p) => _menu_sub_view_top_bar_docs.MenuSubViewTopBarDocs(
        label: p['label'] as String,
      ),
      loader: _menu_sub_view_top_bar_docs.loadLibrary,
    ),
    'search_sub_view_top_bar_docs': ClientLoader(
      (p) => _search_sub_view_top_bar_docs.SearchSubViewTopBarDocs(
        base: p['base'] as String,
        lang: p['lang'] as String,
        placeholder: p['placeholder'] as String,
        label: p['label'] as String,
        noResults: p['noResults'] as String,
        unavailable: p['unavailable'] as String,
        spec: p['spec'] as String?,
      ),
      loader: _search_sub_view_top_bar_docs.loadLibrary,
    ),
    'version_menu_sub_view_top_bar_docs': ClientLoader(
      (p) => _version_menu_sub_view_top_bar_docs.VersionMenuSubViewTopBarDocs(
        label: p['label'] as String,
        links: (p['links'] as List<Object?>)
            .map(
              (i) => _version_menu_sub_view_top_bar_docs
                  .LinkVersionTopBarDocs.fromJson(i as Map<String, Object?>),
            )
            .toList(),
      ),
      loader: _version_menu_sub_view_top_bar_docs.loadLibrary,
    ),
    'copy_component_shared': ClientLoader(
      (p) => _copy_component_shared.CopyComponentShared(
        text: p['text'] as String,
        copy: p['copy'] as String,
        copied: p['copied'] as String,
      ),
      loader: _copy_component_shared.loadLibrary,
    ),
    'journey_map_component_shared': ClientLoader(
      (p) => _journey_map_component_shared.JourneyMapComponentShared(
        texts: _journey_map_component_shared.TextsJourneyMapShared.fromJson(
          p['texts'] as Map<String, Object?>,
        ),
      ),
      loader: _journey_map_component_shared.loadLibrary,
    ),
  },
);
