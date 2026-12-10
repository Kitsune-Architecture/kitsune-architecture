/// The map of the data flow, in place of the static diagram of §5.1 of the
/// current specification: the same map with a camera as the welcome page
/// (`journeyMap` in `welcome.dart`). `web/map.js` moves it; without the
/// script the whole map is shown, with the steps as a list.
///
/// The Markdown keeps its static diagram (`diagrams/data-flow.svg`): it is
/// what GitHub, the downloads and `llms.txt` show. The site puts this map in
/// its place (`extensions.dart`).
library;

import 'site.dart';
import 'welcome.dart';

/// The diagram this map replaces, as `docs/<lang>/<path>` resolves it.
bool isDataFlowDiagram(Site site, String lang, String path, String src) =>
    path.startsWith('${site.current.path}/') &&
    src.endsWith('diagrams/data-flow.svg');

String dataFlowMap(Site site, String lang) => journeyMap(lang);
