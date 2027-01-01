// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/sidebar/panel/panel_sidebar_doc_docs.dart'
    deferred as _panel_sidebar_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/toc/entries/entries_toc_doc_docs.dart'
    deferred as _entries_toc_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/board_welcome_view_home_docs.dart'
    deferred as _board_welcome_view_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/forms_welcome_view_home_docs.dart'
    deferred as _forms_welcome_view_home_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/language_menu_top_bar_view_docs.dart'
    deferred as _language_menu_top_bar_view_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/menu_top_bar_view_docs.dart'
    deferred as _menu_top_bar_view_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/theme_menu_top_bar_view_docs.dart'
    deferred as _theme_menu_top_bar_view_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/version_menu_top_bar_view_docs.dart'
    deferred as _version_menu_top_bar_view_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/search/search_top_bar_docs.dart'
    deferred as _search_top_bar_docs;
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
    'panel_sidebar_doc_docs': ClientLoader(
      (p) => _panel_sidebar_doc_docs.PanelSidebarDocDocs(
        groups: (p['groups'] as List<Object?>)
            .map(
              (i) => _panel_sidebar_doc_docs.GroupPanelSidebarDocDocs.fromJson(
                i as Map<String, Object?>,
              ),
            )
            .toList(),
      ),
      loader: _panel_sidebar_doc_docs.loadLibrary,
    ),
    'entries_toc_doc_docs': ClientLoader(
      (p) => _entries_toc_doc_docs.EntriesTocDocDocs(
        title: p['title'] as String,
        entries: (p['entries'] as List<Object?>)
            .map(
              (i) => _entries_toc_doc_docs.LinkEntriesTocDocDocs.fromJson(
                i as Map<String, Object?>,
              ),
            )
            .toList(),
      ),
      loader: _entries_toc_doc_docs.loadLibrary,
    ),
    'board_welcome_view_home_docs': ClientLoader(
      (p) => _board_welcome_view_home_docs.BoardWelcomeViewHomeDocs(
        toggle: p['toggle'] as String,
        messy: p['messy'] as String,
        tidy: p['tidy'] as String,
        messyCaption: p['messyCaption'] as String,
        tidyCaption: p['tidyCaption'] as String,
        columns: (p['columns'] as List<Object?>)
            .map(
              (i) =>
                  _board_welcome_view_home_docs
                      .ColumnBoardWelcomeHomeDocs.fromJson(
                    i as Map<String, Object?>,
                  ),
            )
            .toList(),
      ),
      loader: _board_welcome_view_home_docs.loadLibrary,
    ),
    'forms_welcome_view_home_docs': ClientLoader(
      (p) => _forms_welcome_view_home_docs.FormsWelcomeViewHomeDocs(
        title: p['title'] as String,
        forms: (p['forms'] as List<Object?>)
            .map(
              (i) => _forms_welcome_view_home_docs.FormWelcomeHomeDocs.fromJson(
                i as Map<String, Object?>,
              ),
            )
            .toList(),
        fixedTitle: p['fixedTitle'] as String,
        fixedText: p['fixedText'] as String,
        teamTitle: p['teamTitle'] as String,
        teamText: p['teamText'] as String,
        rules: p['rules'] as String,
      ),
      loader: _forms_welcome_view_home_docs.loadLibrary,
    ),
    'language_menu_top_bar_view_docs': ClientLoader(
      (p) => _language_menu_top_bar_view_docs.LanguageMenuTopBarViewDocs(
        label: p['label'] as String,
        shortLabel: p['shortLabel'] as String,
        title: p['title'] as String,
        links: (p['links'] as List<Object?>)
            .map(
              (i) => _language_menu_top_bar_view_docs
                  .LinkLanguageTopBarDocs.fromJson(i as Map<String, Object?>),
            )
            .toList(),
      ),
      loader: _language_menu_top_bar_view_docs.loadLibrary,
    ),
    'menu_top_bar_view_docs': ClientLoader(
      (p) => _menu_top_bar_view_docs.MenuTopBarViewDocs(
        label: p['label'] as String,
      ),
      loader: _menu_top_bar_view_docs.loadLibrary,
    ),
    'theme_menu_top_bar_view_docs': ClientLoader(
      (p) => _theme_menu_top_bar_view_docs.ThemeMenuTopBarViewDocs(
        title: p['title'] as String,
        system: p['system'] as String,
        light: p['light'] as String,
        dark: p['dark'] as String,
      ),
      loader: _theme_menu_top_bar_view_docs.loadLibrary,
    ),
    'version_menu_top_bar_view_docs': ClientLoader(
      (p) => _version_menu_top_bar_view_docs.VersionMenuTopBarViewDocs(
        label: p['label'] as String,
        shortLabel: p['shortLabel'] as String,
        links: (p['links'] as List<Object?>)
            .map(
              (i) => _version_menu_top_bar_view_docs
                  .LinkVersionTopBarDocs.fromJson(i as Map<String, Object?>),
            )
            .toList(),
      ),
      loader: _version_menu_top_bar_view_docs.loadLibrary,
    ),
    'search_top_bar_docs': ClientLoader(
      (p) => _search_top_bar_docs.SearchTopBarDocs(
        base: p['base'] as String,
        lang: p['lang'] as String,
        placeholder: p['placeholder'] as String,
        label: p['label'] as String,
        noResults: p['noResults'] as String,
        unavailable: p['unavailable'] as String,
        spec: p['spec'] as String?,
      ),
      loader: _search_top_bar_docs.loadLibrary,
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
