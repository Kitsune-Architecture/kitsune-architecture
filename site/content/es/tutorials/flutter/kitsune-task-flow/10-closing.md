---
title: "Cierre"
version: "1.0"
spec: "3.0"
---
# 9 · Cierre

## 9.1 Lo que construimos

Al terminar las etapas, `kitsune_task_flow` usa Kitsune entero, salvo lo que no necesita:

| Etapa | Qué idea de Kitsune añade |
|---|---|
| 0 | Las tres capas, `configs/` y los barriles |
| 1 | `core/`: el data rule, la respuesta única, los fallos con su clave, la policy y la frontera de error |
| 2 | La primera pantalla: el injection, la lógica, la página y su vista, y las frases de los fallos |
| 3 | El router, navegar por nombre y el fallo «no encontrado» |
| 4 | Un segundo dominio, la relación por id y una lógica que vive en su pantalla |
| 5 | La operación continua, apagar la escucha, el caso atómico entre dominios, los consumers coordinadores y el comprobante |
| 6 | El layout con su navegación, y lo que se comparte en `shared/` |
| 7 | Los dobles, las pruebas de arquitectura y las capturas por script |

**Lo que no aparece**, porque la app no lo necesita: el control de acceso, el *shared kernel* y el efecto secundario no atómico. Están en la [Base](../../../spec/index.md). El presenter no aparece porque es una pieza del backend.

## 9.2 Anexo A · El mapa de `interface/`

```text
interface/
├── app/
│   ├── router/
│   │   ├── home/home_router_app.dart    Las rutas del layout home (ShellRoute)
│   │   ├── pages/pages_router_app.dart  Las páginas independientes
│   │   └── router_app.dart              Junta las dos
│   └── app_interface.dart
├── layouts/
│   ├── home/
│   │   ├── home_layout.dart             El marco, y la puerta de sus páginas
│   │   ├── views/navigation/            NavigationViewHome
│   │   └── pages/
│   │       ├── projects/
│   │       │   ├── logic/projects/      ProjectsLogicHome
│   │       │   ├── views/project_list/  ProjectListViewProjectsHome
│   │       │   └── projects_page_home.dart
│   │       ├── about/about_page_home.dart
│   │       └── pages_home.dart
│   └── layouts_interface.dart
├── pages/
│   ├── project_detail/
│   │   ├── logic/                       ProjectDetailLogic · TasksLogicProjectDetail
│   │   ├── views/                       HeaderViewProjectDetail · TaskListViewProjectDetail
│   │   └── project_detail_page.dart
│   └── pages_interface.dart
├── shared/
│   ├── components/                      ButtonComponentShared · MessageComponentShared
│   ├── dialogs/                         TextDialogShared
│   ├── extensions/                      DateExtensionShared · FailureExtensionShared
│   ├── helpers/                         FailuresHelperShared
│   ├── injections/                      Uno por consumer: projectsInjectionProvider, removalProjectsInjectionProvider…
│   └── shared_interface.dart
└── interface.dart
```

## 9.3 Anexo B · Para revisar tu `interface/`

Una lista corta. Lo que manda son la [Base](../../../spec/index.md) y [Kitsune para pantallas](../../../implementations/screens/kitsune-screens.md); esto solo ayuda a mirar.

- **El injection es el único sitio que decide qué service se usa**, uno por consumer, en `shared/injections/`.
- **La lógica coordina y guarda el estado de pantalla; no decide negocio.** Lee las respuestas con `.resolve()`.
- **Un fallo llega a la persona por el ayudante de los fallos**, que resuelve por el tipo refinado, la clave y el tipo. **Nadie lee `message`.**
- **La interfaz no construye ni modifica data rules**: lo que cambia un dato entra por el consumer.
- **Una lógica que usa una sola pantalla vive en ella**; la que comparten varias, en `shared/`.
- **Una página es una ruta; un layout se navega por páginas que son rutas.** El layout es un `ShellRoute` y sus rutas viven en su carpeta de `app/router/`.
- **Se navega por nombre**; `Navigator` solo cierra el diálogo que uno abrió.
- **Página → vista → sub-vista → parte.** La página es la única entrada a sus vistas; la parte no lee la lógica.
- **El dueño va en el nombre**, al final: `TaskListViewProjectDetail`, `ProjectsLogicHome`, `MessageComponentShared`.
- **Un componente es independiente**: no lee lógica ni importa `core/`.
- **Un grupo con un solo archivo real no necesita otra puerta**: ese archivo ya lo es.
- **Los `.g.dart` no cuentan** para la estructura.
- **Las pruebas de arquitectura están en verde**: la herramienta y las del proyecto. Sus excepciones no crecen, y el mapa no se cambia para que pasen.
