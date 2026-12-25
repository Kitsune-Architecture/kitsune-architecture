---
title: "Cierre"
version: "1.0"
spec: "3.0"
---
# 6 · Cierre

**El sitio está terminado**: una portada y una página por proyecto, generadas desde sus archivos, con un filtro y una búsqueda que responden en el navegador. Queda publicarlo, y repasar lo construido.

## 6.1 Publicar bajo una ruta

GitHub Pages sirve un sitio bajo el nombre de su repositorio: `/kitsune_task_board/`, no `/`. **Todo lo que apunta dentro del sitio tiene que llevar esa base delante**: los enlaces, el script del navegador y el índice de búsqueda. La da `BOARD_BASE`, y se usa la misma en los tres pasos. **Al compilar y al escribir el índice es una definición de compilación**, porque la lee `configs/`, que no sabe quién la corre; al servir, una variable, porque la herramienta está fuera de `lib/`:

```sh
jaspr build --dart-define=BOARD_BASE=/kitsune_task_board/
dart run -DBOARD_BASE=/kitsune_task_board/ tool/after_build.dart
BOARD_BASE=/kitsune_task_board/ dart run tool/serve.dart
```

Tres detalles lo hacen posible, y los tres ya se vieron:

- **Sin `<base>` en el documento**: mandaría los enlaces a un `#ancla` a la raíz.
- **El script del navegador lo declara la aplicación**, con la base delante. Jaspr lo escribiría desde la raíz del dominio, así que el archivo de arranque no le da `clientId`.
- **Las rutas no terminan en `/`, y las direcciones sí**: el router no admite la barra final, y cada página estática es la carpeta de su `index.html`. Un ayudante, `urlOf`, pasa de una a otra.

## 6.2 Lo construido

| Capa | Qué tiene | Entorno |
|---|---|---|
| `configs/` | Las constantes del sitio y de los estilos; el entorno | Los dos; el entorno, de la generación |
| `core/rules/` | Data rules, policies, contratos, consumers y la respuesta | Los dos, sin saberlo |
| `core/uses/` | Services, origins y adapters | Los dos; cada service, del entorno de su `infra/` |
| `core/infra/` | Los archivos (`@Import.onServer`), la red y el registro | Cada uno, el suyo |
| `interface/app/` | El documento, el router y los estilos globales | Generación |
| `interface/layouts/` | El marco, sus páginas, sus vistas y la lógica de la búsqueda | Generación; las piezas `@client`, también el navegador |
| `interface/shared/` | Injections, lógicas, componentes, ayudantes, textos y salidas | Según quién lo use |

## 6.3 Una lista para revisar el tuyo

- [ ] **Cada import entra por el barril que le toca**: el del contenedor más alto que contiene lo que se importa y no contiene a quien importa. Sin excepción por entorno.
- [ ] **Todo compila en los dos entornos**: lo que solo existe al generar se importa con `@Import.onServer`, y lo que solo existe en el navegador, con `@Import.onWeb`.
- [ ] **El navegador no instancia nada de la generación**: sus injections solo nombran piezas que sirven en el navegador.
- [ ] **Una página que necesita datos espera a una lógica**, nunca a un consumer ni a la fuente.
- [ ] **Ante un fallo al generar, la lógica decide por el tipo**: un aviso declarado o parar la compilación. Nunca una página vacía sin decir por qué.
- [ ] **`@client` solo en la pieza interactiva más alta**, y lo que recibe son tipos simples o un tipo de `interface/` con su `@encoder` y su `@decoder`. Nunca un data rule.
- [ ] **El estado de una sola pieza vive en su `State`**; el que cruza piezas, en una lógica.
- [ ] **Lo que se escribe al generar pasa por `core/`**: la interfaz arma la salida y un consumer la escribe.
- [ ] **Los estilos cuelgan de la clase de su pieza**, y los valores compartidos son constantes por su papel.
- [ ] **Las pruebas de arquitectura pueden fallar**: rompe el código a propósito y mira que fallen.

## 6.4 Lo que sigue

Lo que un proyecto Kitsune en Jaspr tiene que cumplir está en [Kitsune para pantallas](../../../implementations/screens/kitsune-screens.md), y lo que es igual en cualquier interfaz, en la [Documentación Base](../../../spec/index.md). Un caso que no cubre ninguno de los dos es un **caso abierto** ([§1.4.1](../../../spec/01-introduction.md#141-un-caso-que-la-base-no-cubre)): se resuelve sin contradecir ninguna regla y se declara en `kitsune.json`.
