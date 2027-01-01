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
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/sidebar/panel/panel_sidebar_doc_docs.dart'
    as _panel_sidebar_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/sidebar/sidebar_view_doc_docs.dart'
    as _sidebar_view_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/toc/entries/entries_toc_doc_docs.dart'
    as _entries_toc_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/doc/views/toc/toc_view_doc_docs.dart'
    as _toc_view_doc_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/home_footer/home_footer_view_home_docs.dart'
    as _home_footer_view_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/board_welcome_view_home_docs.dart'
    as _board_welcome_view_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/boxes_welcome_view_home_docs.dart'
    as _boxes_welcome_view_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/container/forms_welcome_view_home_docs.dart'
    as _forms_welcome_view_home_docs;
import 'package:kitsune_site/interface/layouts/docs/pages/home/views/welcome/welcome_view_home_docs.dart'
    as _welcome_view_home_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/language_menu_top_bar_view_docs.dart'
    as _language_menu_top_bar_view_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/menu_top_bar_view_docs.dart'
    as _menu_top_bar_view_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/theme_menu_top_bar_view_docs.dart'
    as _theme_menu_top_bar_view_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/container/version_menu_top_bar_view_docs.dart'
    as _version_menu_top_bar_view_docs;
import 'package:kitsune_site/interface/layouts/docs/views/top_bar/search/search_top_bar_docs.dart'
    as _search_top_bar_docs;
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
    _panel_sidebar_doc_docs.PanelSidebarDocDocs:
        ClientTarget<_panel_sidebar_doc_docs.PanelSidebarDocDocs>(
          'panel_sidebar_doc_docs',
          params: __panel_sidebar_doc_docsPanelSidebarDocDocs,
        ),
    _entries_toc_doc_docs.EntriesTocDocDocs:
        ClientTarget<_entries_toc_doc_docs.EntriesTocDocDocs>(
          'entries_toc_doc_docs',
          params: __entries_toc_doc_docsEntriesTocDocDocs,
        ),
    _board_welcome_view_home_docs.BoardWelcomeViewHomeDocs:
        ClientTarget<_board_welcome_view_home_docs.BoardWelcomeViewHomeDocs>(
          'board_welcome_view_home_docs',
          params: __board_welcome_view_home_docsBoardWelcomeViewHomeDocs,
        ),
    _forms_welcome_view_home_docs.FormsWelcomeViewHomeDocs:
        ClientTarget<_forms_welcome_view_home_docs.FormsWelcomeViewHomeDocs>(
          'forms_welcome_view_home_docs',
          params: __forms_welcome_view_home_docsFormsWelcomeViewHomeDocs,
        ),
    _language_menu_top_bar_view_docs.LanguageMenuTopBarViewDocs:
        ClientTarget<
          _language_menu_top_bar_view_docs.LanguageMenuTopBarViewDocs
        >(
          'language_menu_top_bar_view_docs',
          params: __language_menu_top_bar_view_docsLanguageMenuTopBarViewDocs,
        ),
    _menu_top_bar_view_docs.MenuTopBarViewDocs:
        ClientTarget<_menu_top_bar_view_docs.MenuTopBarViewDocs>(
          'menu_top_bar_view_docs',
          params: __menu_top_bar_view_docsMenuTopBarViewDocs,
        ),
    _theme_menu_top_bar_view_docs.ThemeMenuTopBarViewDocs:
        ClientTarget<_theme_menu_top_bar_view_docs.ThemeMenuTopBarViewDocs>(
          'theme_menu_top_bar_view_docs',
          params: __theme_menu_top_bar_view_docsThemeMenuTopBarViewDocs,
        ),
    _version_menu_top_bar_view_docs.VersionMenuTopBarViewDocs:
        ClientTarget<_version_menu_top_bar_view_docs.VersionMenuTopBarViewDocs>(
          'version_menu_top_bar_view_docs',
          params: __version_menu_top_bar_view_docsVersionMenuTopBarViewDocs,
        ),
    _search_top_bar_docs.SearchTopBarDocs:
        ClientTarget<_search_top_bar_docs.SearchTopBarDocs>(
          'search_top_bar_docs',
          params: __search_top_bar_docsSearchTopBarDocs,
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
    ..._home_footer_view_home_docs.HomeFooterViewHomeDocs.styles,
    ..._welcome_view_home_docs.WelcomeViewHomeDocs.styles,
    ..._board_welcome_view_home_docs.BoardWelcomeViewHomeDocs.styles,
    ..._boxes_welcome_view_home_docs.BoxesWelcomeViewHomeDocs.styles,
    ..._forms_welcome_view_home_docs.FormsWelcomeViewHomeDocs.styles,
    ..._top_bar_view_docs.TopBarViewDocs.styles,
    ..._language_menu_top_bar_view_docs.LanguageMenuTopBarViewDocs.styles,
    ..._menu_top_bar_view_docs.MenuTopBarViewDocs.styles,
    ..._theme_menu_top_bar_view_docs.ThemeMenuTopBarViewDocs.styles,
    ..._version_menu_top_bar_view_docs.VersionMenuTopBarViewDocs.styles,
    ..._search_top_bar_docs.SearchTopBarDocs.styles,
    ..._button_component_shared.ButtonComponentShared.styles,
    ..._content_component_shared.ContentComponentShared.styles,
    ..._footer_component_shared.FooterComponentShared.styles,
    ..._journey_map_component_shared.JourneyMapComponentShared.styles,
    ..._tab_component_shared.TabComponentShared.styles,
  ],
);

Map<String, Object?> __panel_sidebar_doc_docsPanelSidebarDocDocs(
  _panel_sidebar_doc_docs.PanelSidebarDocDocs c,
) => {'groups': c.groups.map((i) => i.toJson()).toList()};
Map<String, Object?> __entries_toc_doc_docsEntriesTocDocDocs(
  _entries_toc_doc_docs.EntriesTocDocDocs c,
) => {'title': c.title, 'entries': c.entries.map((i) => i.toJson()).toList()};
Map<String, Object?> __board_welcome_view_home_docsBoardWelcomeViewHomeDocs(
  _board_welcome_view_home_docs.BoardWelcomeViewHomeDocs c,
) => {
  'toggle': c.toggle,
  'messy': c.messy,
  'tidy': c.tidy,
  'messyCaption': c.messyCaption,
  'tidyCaption': c.tidyCaption,
  'columns': c.columns.map((i) => i.toJson()).toList(),
};
Map<String, Object?> __forms_welcome_view_home_docsFormsWelcomeViewHomeDocs(
  _forms_welcome_view_home_docs.FormsWelcomeViewHomeDocs c,
) => {
  'title': c.title,
  'forms': c.forms.map((i) => i.toJson()).toList(),
  'fixedTitle': c.fixedTitle,
  'fixedText': c.fixedText,
  'teamTitle': c.teamTitle,
  'teamText': c.teamText,
  'rules': c.rules,
};
Map<String, Object?>
__language_menu_top_bar_view_docsLanguageMenuTopBarViewDocs(
  _language_menu_top_bar_view_docs.LanguageMenuTopBarViewDocs c,
) => {
  'label': c.label,
  'shortLabel': c.shortLabel,
  'title': c.title,
  'links': c.links.map((i) => i.toJson()).toList(),
};
Map<String, Object?> __menu_top_bar_view_docsMenuTopBarViewDocs(
  _menu_top_bar_view_docs.MenuTopBarViewDocs c,
) => {'label': c.label};
Map<String, Object?> __theme_menu_top_bar_view_docsThemeMenuTopBarViewDocs(
  _theme_menu_top_bar_view_docs.ThemeMenuTopBarViewDocs c,
) => {'title': c.title, 'system': c.system, 'light': c.light, 'dark': c.dark};
Map<String, Object?> __version_menu_top_bar_view_docsVersionMenuTopBarViewDocs(
  _version_menu_top_bar_view_docs.VersionMenuTopBarViewDocs c,
) => {
  'label': c.label,
  'shortLabel': c.shortLabel,
  'links': c.links.map((i) => i.toJson()).toList(),
};
Map<String, Object?> __search_top_bar_docsSearchTopBarDocs(
  _search_top_bar_docs.SearchTopBarDocs c,
) => {
  'base': c.base,
  'lang': c.lang,
  'placeholder': c.placeholder,
  'label': c.label,
  'noResults': c.noResults,
  'unavailable': c.unavailable,
  'spec': c.spec,
};
Map<String, Object?> __copy_component_sharedCopyComponentShared(
  _copy_component_shared.CopyComponentShared c,
) => {'text': c.text, 'copy': c.copy, 'copied': c.copied};
Map<String, Object?> __journey_map_component_sharedJourneyMapComponentShared(
  _journey_map_component_shared.JourneyMapComponentShared c,
) => {'texts': c.texts.toJson()};
