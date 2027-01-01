---
title: "Patrones de edición"
version: "1.0"
spec: "3.0"
---
# 8 · Patrones de edición

**Cómo entra en el núcleo una edición interactiva**: un editor de texto, un lienzo, un panel de propiedades. `kitsune_task_flow` no tiene ninguna (sus formularios mandan un nombre y ya), así que este capítulo no sale del ejemplo: son **patrones**, no reglas. Aplican la Base a un caso en que es fácil equivocarse, porque una pantalla de edición tiene mucho estado y la tentación de decidir en ella es grande.

**El riesgo que evitan**: que la pantalla acabe decidiendo cómo cambia el dato. Entonces hay dos sitios que deciden (la pantalla y el núcleo), y lo que se ve y lo que se guarda pueden discrepar.

Los ejemplos de código son ilustrativos, para un dominio de notas imaginario.

## 8.1 La edición entra por un comando del dominio

**Cada gesto que edita se traduce en un comando, y todos entran por una sola operación inmediata** del dominio:

```dart
// En el consumer del dominio: una operación para todas las ediciones.
ResponseRule<EditedNotesDataRule> edit(
  ContentNotesDataRule content,
  SelectionNotesDataRule selection,
  CommandNotesDataRule command,
);
```

- **El comando es un dato del dominio**: teclear, partir un párrafo, pegar, aplicar un estilo, mover una imagen. Vive en `core/rules/data/` como cualquier data rule.
- **El service lo reparte entre sus policies**, y la respuesta es **el contenido nuevo y la selección que deja**.
- **La lógica traduce el gesto a un comando** y adopta la respuesta por **su única puerta**: un solo método que recibe el resultado y actualiza el estado.

**Por qué una sola operación**: cada comando nuevo es un caso más del mismo `switch`, no un método más en el consumer, en el service y en la lógica. Y la respuesta siempre tiene la misma forma, así que la lógica la adopta siempre igual.

## 8.2 Deshacer es de la lógica

**Deshacer y rehacer son historia de la pantalla, no del dato**: la lógica guarda los estados que adoptó y vuelve a uno. Como todo cambio entra por la misma puerta, la historia sale sola: cada respuesta adoptada es un paso.

## 8.3 Los ids los acuña el servicio

**Una vista no inventa ids.** Un párrafo nuevo, una imagen pegada: su id lo pone el service al aplicar el comando. Si los acuñara la pantalla, dos pantallas podrían acuñar el mismo.

## 8.4 Las vistas no construyen

**Una vista no construye ni modifica data rules**, ni siquiera para algo tan pequeño como un valor por defecto. Lo vigila una prueba de arquitectura (*La lógica de negocio no va en la interfaz*, en [Kitsune para pantallas](../../../implementations/screens/kitsune-screens.md#11-la-lógica-de-negocio-no-va-en-la-interfaz)):

- **un valor por defecto es un getter** del data rule o una respuesta del núcleo, no un constructor en la vista;
- **un formulario manda un comando**, no un data rule armado a mano;
- **lo provisional de un gesto** (cómo quedaría mientras se arrastra) **pide la misma operación sin escribir**: la pantalla pregunta en cada movimiento y, al soltar, se escribe eso.

## 8.5 Lo que la pantalla necesita al pintar, como función

Hay reglas del producto que la pantalla necesita **para pintar**: cuánto cabe en una línea, dónde se parte una página, cuánta sangría admite un párrafo. **No se reescriben en la interfaz: la vista las recibe como función, y esa función se la pregunta al núcleo por su consumer.**

```dart
// En la lógica: la función que recibe la vista pregunta al consumer.
int pageBreakOf(String text) => _notes.pageBreakOf(text).resolve(
  onSuccess: (at, _) => at,
  onFailure: (_) => text.length,
);

// En la página: la vista recibe la regla; no la copia.
PageViewEditor(breakOf: logic.pageBreakOf)
```

Así **lo que se ve y lo que se guarda no pueden discrepar**: los dos salen de la misma policy, que solo invoca su service ([R42](../../../spec/07-rules.md#r42)). **La operación es inmediata** ([§5.6](../../../spec/05-data-flow.md#56-tiempo-real)), porque no espera a nada, y por eso se puede pedir al pintar.

## 8.6 Un gesto dice lo que hizo; el núcleo decide qué cambia

**La pantalla manda lo que hizo la persona**, no el resultado que calculó: *soltó este marcador en esta posición*, no *el margen izquierdo pasa a 3 cm*. **Qué cambia lo decide el dominio**: qué margen, de qué sección, con qué límites.

**El comando lleva el cambio, no el valor**: *girar a la derecha*, *voltear*, *quitar el borde*, en vez de *el ángulo es 90*. El panel nombra **qué** cambia, y la policy decide **cómo**. Si mañana el producto cambia de opinión sobre cómo gira una imagen, cambia la policy y ninguna pantalla.

## 8.7 ¿Es una policy o es del dato?

Una consulta que resuelve **las propias coordenadas de un dato** (qué extremo de una selección va primero) es del propio data rule, si solo lee. **Si elige, es una policy, aunque solo lea**. La pregunta que lo decide:

> **¿Cambiaría la respuesta si el producto cambiara de opinión sobre cómo se comporta?** Si cambiaría, es una policy, y la pantalla la pide por el consumer.
