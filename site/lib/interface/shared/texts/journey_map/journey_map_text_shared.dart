/// The words of the map of the journey (`JourneyMapComponentShared`), in
/// each language: the welcome page shows it, and so does §5.1 of the current
/// version, in place of its diagram.
library;

import 'package:kitsune_site/interface/shared/components/components_shared.dart';

const journeyMapTexts = <String, TextsJourneyMapShared>{
  'es': TextsJourneyMapShared(
    title: 'Un viaje de ida y vuelta',
    scenes: ['Panorama', 'La entrada', 'El corazón', 'Los ajustes'],
    zones: {
      'ui': ('La entrada', 'interface/'),
      'core': ('El corazón', 'core/'),
      'configs': ('Los ajustes', 'configs/'),
    },
    chips: ['Nombre de la app', 'Versión', 'Servidor', 'Entorno'],
    view: ('Quien recibe', 'vista o ruta'),
    button: 'Guardar tarea',
    coreLabel: 'core/ · el corazón del proyecto',
    frameLabel: ('Lo que organiza', 'quien lo hace'),
    legend: ['Ida', 'Vuelta', 'Consulta: va y vuelve'],
    nodes: {
      'logic': ('La coordinación', 'la lógica'),
      'injection': ('La conexión', 'injections/'),
      'door': ('La puerta', 'Consumer Rule'),
      'service': ('Quien lo hace', 'Service Use'),
      'outside': ('La salida', 'core/infra/'),
      'origin': ('El dato crudo', 'Origin Use'),
      'adapter': ('El traductor', 'Adapter Use'),
      'data': ('El dato limpio', 'Data Rule'),
      'policy': ('Las reglas', 'Policy Rule'),
      'response': ('La respuesta', 'ResponseRule<T>'),
    },
    steps: [
      'Desde lejos, un proyecto Kitsune tiene *tres partes*: *la entrada y '
          'salida* (`interface/`), por donde piden las personas u otros '
          'sistemas; *el corazón* (`core/`), donde se hace el trabajo; y '
          '*los ajustes* (`configs/`), lo global del proyecto. La entrada '
          'pide, el corazón responde, y los ajustes los leen los dos.',
      'De cerca, en *la entrada y salida*, alguien recibe la petición. En '
          'una app es *la vista*, cuando una persona pulsa «Guardar tarea»; '
          'en un servidor es *una ruta*, cuando otro sistema llama a su API. '
          'Ninguna guarda nada ella misma: *se lo pide a la lógica*.',
      '*La lógica* coordina lo que se pide. Vive *junto a esa pantalla o '
          'ese grupo de rutas*, o *con lo global* de la entrada si la usan '
          'varias: lo decide el proyecto. En una app, además, guarda el estado '
          'de la pantalla.',
      'La lógica no construye la puerta del corazón: *la toma de la '
          'conexión* (`injections/`, una sola en toda la entrada), el único '
          'sitio que decide qué pieza concreta hay detrás de cada puerta.',
      'A través de la conexión, la petición entra en el corazón por *su '
          'única puerta*. Quien pide no sabe qué hay detrás.',
      'Dentro del corazón, la puerta se la pasa a *quien lo hace*, que '
          'organiza el trabajo paso a paso: es el único que coordina a los '
          'demás.',
      'Para guardar o leer, usa *la salida*: la única pieza que habla con el '
          'exterior. Para saber adónde ir, mira *los ajustes*, como la '
          'dirección del servidor.',
      'Llega *el dato crudo*, tal como lo da la fuente. *El traductor* lo '
          'convierte en *el dato limpio*, el que entiende todo el proyecto.',
      'Si hay que decidir algo del negocio («¿esta tarea ya venció?»), se lo '
          'pregunta a *las reglas*, con el dato limpio. Las reglas solo '
          'deciden.',
      'Al final hay *una respuesta, siempre con la misma forma*: salió bien, '
          'con el dato; o salió mal, con el motivo.',
      'La respuesta sale del corazón *por la misma puerta* y vuelve a '
          '*la lógica*, que la recibe y decide qué hacer con ella.',
      'Y *quien recibió la petición* entrega el resultado, sin saber nada '
          'del corazón: la vista lo muestra; en un servidor, el presenter le '
          'da la forma que espera el cliente.',
      'Y *los ajustes*: el nombre de la app, su versión, la dirección del '
          'servidor, el entorno. *No dependen de nadie*: la entrada y el '
          'corazón solo los leen.',
    ],
    play: 'Desde el principio',
    prev: 'Paso anterior',
    next: 'Paso siguiente',
  ),
  'en': TextsJourneyMapShared(
    title: 'A round trip',
    scenes: ['Overview', 'The way in', 'The heart', 'The settings'],
    zones: {
      'ui': ('The way in', 'interface/'),
      'core': ('The heart', 'core/'),
      'configs': ('The settings', 'configs/'),
    },
    chips: ['App name', 'Version', 'Server', 'Environment'],
    view: ('The receiver', 'view or route'),
    button: 'Save task',
    coreLabel: 'core/ · the heart of the project',
    frameLabel: ('What the doer', 'organizes'),
    legend: ['There', 'Back', 'Consultation: there and back'],
    nodes: {
      'logic': ('Coordination', 'the logic'),
      'injection': ('The wiring', 'injections/'),
      'door': ('The door', 'Consumer Rule'),
      'service': ('The doer', 'Service Use'),
      'outside': ('The way out', 'core/infra/'),
      'origin': ('The raw data', 'Origin Use'),
      'adapter': ('The translator', 'Adapter Use'),
      'data': ('The clean data', 'Data Rule'),
      'policy': ('The rules', 'Policy Rule'),
      'response': ('The answer', 'ResponseRule<T>'),
    },
    steps: [
      'From afar, a Kitsune project has *three parts*: *the way in and '
          'out* (`interface/`), where people or other systems ask; *the '
          'heart* (`core/`), where the work is done; and *the settings* '
          '(`configs/`), what is global to the project. The way in asks, the '
          'heart answers, and both read the settings.',
      'Up close, in *the way in and out*, someone takes the request. In an '
          'app it is *the view*, when a person presses "Save task"; in a '
          'server it is *a route*, when another system calls its API. Neither '
          'saves anything itself: *it asks the logic*.',
      '*The logic* coordinates what is asked. It lives *next to that '
          'screen or that group of routes*, or *with what is global* to the '
          'way in if several use it: the project decides. In an app, it also '
          'keeps the state of the screen.',
      'The logic does not build the door of the heart: *it takes it from '
          'the wiring* (`injections/`, just one in the whole way in), the only '
          'place that decides which concrete piece sits behind each door.',
      'Through the wiring, the request enters the heart through *its only '
          'door*. Whoever asks does not know what is behind it.',
      'Inside the heart, the door hands it to *the doer*, who organizes the '
          'work step by step: the only one that coordinates the others.',
      'To save or read, it uses *the way out*: the only piece that talks to '
          'the outside. To know where to go, it looks at *the settings*, such '
          'as the address of the server.',
      'In comes *the raw data*, just as the source gives it. *The '
          'translator* turns it into *the clean data*, the kind the whole '
          'project understands.',
      'If something about the business has to be decided ("is this task '
          'overdue?"), it asks *the rules*, with the clean data. The rules '
          'only decide.',
      'In the end there is *an answer, always in the same shape*: it went '
          'well, with the data; or it went wrong, with the reason.',
      'The answer leaves the heart *through the same door* and goes back to '
          '*the logic*, which receives it and decides what to do with it.',
      'And *whoever took the request* delivers the result, knowing nothing '
          'about the heart: the view shows it; in a server, the presenter '
          'gives it the shape the client expects.',
      'And *the settings*: the name of the app, its version, the address of '
          'the server, the environment. *They depend on nobody*: the way in '
          'and the heart only read them.',
    ],
    play: 'From the start',
    prev: 'Previous step',
    next: 'Next step',
  ),
};
