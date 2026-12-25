// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:kitsune_site/interface/app/styles/styles_app.dart'
    as _styles_app;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/banner/banner_view_doc_docs.dart'
    as _banner_view_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/pager/pager_view_doc_docs.dart'
    as _pager_view_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/sidebar/container/panel_sub_view_sidebar_doc_docs.dart'
    as _panel_sub_view_sidebar_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/sidebar/sidebar_view_doc_docs.dart'
    as _sidebar_view_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/toc/container/entries_sub_view_toc_doc_docs.dart'
    as _entries_sub_view_toc_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/toc/toc_view_doc_docs.dart'
    as _toc_view_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/components/nest/nest_component_home_docs.dart'
    as _nest_component_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/home_footer/home_footer_view_home_docs.dart'
    as _home_footer_view_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/board_sub_view_welcome_home_docs.dart'
    as _board_sub_view_welcome_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/levels_sub_view_welcome_home_docs.dart'
    as _levels_sub_view_welcome_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/welcome_view_home_docs.dart'
    as _welcome_view_home_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/language_menu_sub_view_top_bar_docs.dart'
    as _language_menu_sub_view_top_bar_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/menu_sub_view_top_bar_docs.dart'
    as _menu_sub_view_top_bar_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/search_sub_view_top_bar_docs.dart'
    as _search_sub_view_top_bar_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/version_menu_sub_view_top_bar_docs.dart'
    as _version_menu_sub_view_top_bar_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/top_bar_view_docs.dart'
    as _top_bar_view_docs;
import 'package:kitsune_site/interface/layouts/docs/docs_layout.dart'
    as _docs_layout;
import 'package:kitsune_site/interface/shared/components/button/button_component_shared.dart'
    as _button_component_shared;
import 'package:kitsune_site/interface/shared/components/content/content_component_shared.dart'
    as _content_component_shared;
import 'package:kitsune_site/interface/shared/components/copy/copy_component_shared.dart'
    as _copy_component_shared;
import 'package:kitsune_site/interface/shared/components/footer/footer_component_shared.dart'
    as _footer_component_shared;
import 'package:kitsune_site/interface/shared/components/journey_map/journey_map_component_shared.dart'
    as _journey_map_component_shared;
import 'package:kitsune_site/interface/shared/components/tab/tab_component_shared.dart'
    as _tab_component_shared;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'main.client.dart.js',
  clients: {
    _panel_sub_view_sidebar_doc_docs.PanelSubViewSidebarDocDocs:
        ClientTarget<
          _panel_sub_view_sidebar_doc_docs.PanelSubViewSidebarDocDocs
        >(
          'panel_sub_view_sidebar_doc_docs',
          params: __panel_sub_view_sidebar_doc_docsPanelSubViewSidebarDocDocs,
        ),
    _entries_sub_view_toc_doc_docs.EntriesSubViewTocDocDocs:
        ClientTarget<_entries_sub_view_toc_doc_docs.EntriesSubViewTocDocDocs>(
          'entries_sub_view_toc_doc_docs',
          params: __entries_sub_view_toc_doc_docsEntriesSubViewTocDocDocs,
        ),
    _board_sub_view_welcome_home_docs.BoardSubViewWelcomeHomeDocs:
        ClientTarget<
          _board_sub_view_welcome_home_docs.BoardSubViewWelcomeHomeDocs
        >(
          'board_sub_view_welcome_home_docs',
          params: __board_sub_view_welcome_home_docsBoardSubViewWelcomeHomeDocs,
        ),
    _levels_sub_view_welcome_home_docs.LevelsSubViewWelcomeHomeDocs:
        ClientTarget<
          _levels_sub_view_welcome_home_docs.LevelsSubViewWelcomeHomeDocs
        >(
          'levels_sub_view_welcome_home_docs',
          params:
              __levels_sub_view_welcome_home_docsLevelsSubViewWelcomeHomeDocs,
        ),
    _language_menu_sub_view_top_bar_docs.LanguageMenuSubViewTopBarDocs:
        ClientTarget<
          _language_menu_sub_view_top_bar_docs.LanguageMenuSubViewTopBarDocs
        >(
          'language_menu_sub_view_top_bar_docs',
          params:
              __language_menu_sub_view_top_bar_docsLanguageMenuSubViewTopBarDocs,
        ),
    _menu_sub_view_top_bar_docs.MenuSubViewTopBarDocs:
        ClientTarget<_menu_sub_view_top_bar_docs.MenuSubViewTopBarDocs>(
          'menu_sub_view_top_bar_docs',
          params: __menu_sub_view_top_bar_docsMenuSubViewTopBarDocs,
        ),
    _search_sub_view_top_bar_docs.SearchSubViewTopBarDocs:
        ClientTarget<_search_sub_view_top_bar_docs.SearchSubViewTopBarDocs>(
          'search_sub_view_top_bar_docs',
          params: __search_sub_view_top_bar_docsSearchSubViewTopBarDocs,
        ),
    _version_menu_sub_view_top_bar_docs.VersionMenuSubViewTopBarDocs:
        ClientTarget<
          _version_menu_sub_view_top_bar_docs.VersionMenuSubViewTopBarDocs
        >(
          'version_menu_sub_view_top_bar_docs',
          params:
              __version_menu_sub_view_top_bar_docsVersionMenuSubViewTopBarDocs,
        ),
    _copy_component_shared.CopyComponentShared:
        ClientTarget<_copy_component_shared.CopyComponentShared>(
          'copy_component_shared',
          params: __copy_component_sharedCopyComponentShared,
        ),
    _journey_map_component_shared.JourneyMapComponentShared:
        ClientTarget<_journey_map_component_shared.JourneyMapComponentShared>(
          'journey_map_component_shared',
          params: __journey_map_component_sharedJourneyMapComponentShared,
        ),
  },
  styles: () => [
    ..._styles_app.stylesApp,
    ..._docs_layout.DocsLayout.styles,
    ..._banner_view_doc_docs.BannerViewDocDocs.styles,
    ..._pager_view_doc_docs.PagerViewDocDocs.styles,
    ..._sidebar_view_doc_docs.SidebarViewDocDocs.styles,
    ..._toc_view_doc_docs.TocViewDocDocs.styles,
    ..._nest_component_home_docs.NestComponentHomeDocs.styles,
    ..._home_footer_view_home_docs.HomeFooterViewHomeDocs.styles,
    ..._welcome_view_home_docs.WelcomeViewHomeDocs.styles,
    ..._board_sub_view_welcome_home_docs.BoardSubViewWelcomeHomeDocs.styles,
    ..._levels_sub_view_welcome_home_docs.LevelsSubViewWelcomeHomeDocs.styles,
    ..._top_bar_view_docs.TopBarViewDocs.styles,
    ..._language_menu_sub_view_top_bar_docs
        .LanguageMenuSubViewTopBarDocs
        .styles,
    ..._menu_sub_view_top_bar_docs.MenuSubViewTopBarDocs.styles,
    ..._search_sub_view_top_bar_docs.SearchSubViewTopBarDocs.styles,
    ..._version_menu_sub_view_top_bar_docs.VersionMenuSubViewTopBarDocs.styles,
    ..._button_component_shared.ButtonComponentShared.styles,
    ..._content_component_shared.ContentComponentShared.styles,
    ..._footer_component_shared.FooterComponentShared.styles,
    ..._journey_map_component_shared.JourneyMapComponentShared.styles,
    ..._tab_component_shared.TabComponentShared.styles,
  ],
);

Map<String, Object?>
__panel_sub_view_sidebar_doc_docsPanelSubViewSidebarDocDocs(
  _panel_sub_view_sidebar_doc_docs.PanelSubViewSidebarDocDocs c,
) => {'groups': c.groups.map((i) => i.toJson()).toList()};
Map<String, Object?> __entries_sub_view_toc_doc_docsEntriesSubViewTocDocDocs(
  _entries_sub_view_toc_doc_docs.EntriesSubViewTocDocDocs c,
) => {'title': c.title, 'entries': c.entries.map((i) => i.toJson()).toList()};
Map<String, Object?>
__board_sub_view_welcome_home_docsBoardSubViewWelcomeHomeDocs(
  _board_sub_view_welcome_home_docs.BoardSubViewWelcomeHomeDocs c,
) => {
  'toggle': c.toggle,
  'messy': c.messy,
  'tidy': c.tidy,
  'messyCaption': c.messyCaption,
  'tidyCaption': c.tidyCaption,
  'columns': c.columns.map((i) => i.toJson()).toList(),
};
Map<String, Object?>
__levels_sub_view_welcome_home_docsLevelsSubViewWelcomeHomeDocs(
  _levels_sub_view_welcome_home_docs.LevelsSubViewWelcomeHomeDocs c,
) => {
  'title': c.title,
  'levels': c.levels.map((i) => i.toJson()).toList(),
  'door': c.door,
};
Map<String, Object?>
__language_menu_sub_view_top_bar_docsLanguageMenuSubViewTopBarDocs(
  _language_menu_sub_view_top_bar_docs.LanguageMenuSubViewTopBarDocs c,
) => {
  'label': c.label,
  'title': c.title,
  'links': c.links.map((i) => i.toJson()).toList(),
};
Map<String, Object?> __menu_sub_view_top_bar_docsMenuSubViewTopBarDocs(
  _menu_sub_view_top_bar_docs.MenuSubViewTopBarDocs c,
) => {'label': c.label};
Map<String, Object?> __search_sub_view_top_bar_docsSearchSubViewTopBarDocs(
  _search_sub_view_top_bar_docs.SearchSubViewTopBarDocs c,
) => {
  'base': c.base,
  'lang': c.lang,
  'placeholder': c.placeholder,
  'label': c.label,
  'noResults': c.noResults,
  'unavailable': c.unavailable,
  'spec': c.spec,
};
Map<String, Object?>
__version_menu_sub_view_top_bar_docsVersionMenuSubViewTopBarDocs(
  _version_menu_sub_view_top_bar_docs.VersionMenuSubViewTopBarDocs c,
) => {'label': c.label, 'links': c.links.map((i) => i.toJson()).toList()};
Map<String, Object?> __copy_component_sharedCopyComponentShared(
  _copy_component_shared.CopyComponentShared c,
) => {'text': c.text, 'copy': c.copy, 'copied': c.copied};
Map<String, Object?> __journey_map_component_sharedJourneyMapComponentShared(
  _journey_map_component_shared.JourneyMapComponentShared c,
) => {'texts': c.texts.toJson()};
