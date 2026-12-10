# Plan · `<prefijo>/<nombre-de-la-rama>`

**Fecha:** \<AAAA-MM-DD> · **Desde:** `<repo>` `<rama de integración>` `<commit>` (y, si hay ramas gemelas, `<repo de documentación>` `<rama>` `<commit>`). **Fila:** \<la fila de la hoja de ruta que construye, si el proyecto tiene una>. **Pedida por** \<quién y cuándo, con sus palabras si las hay>.

> **Estado: ⏳ ESPERANDO LA APROBACIÓN** — \<N> decisiones, abajo.

> **Plantilla de un plan de rama.** Se copia a `notebook/plans/<AAAA-MM-DD>-<repo>-<nombre>.md`. **No
> se toca código ni se crea la rama hasta que la persona diga «aprobado»** (el método, §3 bis; si
> colabora, el de quien mantiene el proyecto, §4 septies). Las decisiones van numeradas, al principio,
> cada una con sus opciones, la recomendada, su porqué y qué cambia si se elige otra; de raíz, y por
> sus méritos (el método, §3). Al aprobarse, el estado pasa a «✅ APROBADO por \<quien lo aprueba> el
> \<fecha>, con \<A en todas | lo elegido>». Se borra este recuadro.

## Lo que hay hoy, contrastado con el código

\<Lo que se midió, no lo que se supone: archivos, recuentos, lo que dice cada documento y si el código lo cumple. Las reglas de Kitsune que aplican, por su identificador.>

## Decisiones

### 1 · \<¿Hace falta? — la primera, si el plan construye algo que un documento da por hecho>

- **A (recomendada): \<la opción>.**
  - **Por qué.** \<Sus méritos en este proyecto, no lo que hace otro programa.>
  - **Lo que cuesta.** \<Si cuesta algo.>
- **B: \<la otra>.** \<Qué cambia si se elige.>

### 2 · \<Pregunta>

- **A (recomendada): \<…>.**
  - **Por qué.** \<…>
- **B: \<…>.** \<Qué cambia.>

## Lo que no es decisión

- **Las ramas**: `<prefijo>/<nombre>` en `<repo>`, desde `<rama de integración>` \<y su gemela en la documentación, si la hay>.
- \<Lo que se hace sin elegir: lo que sale de una regla escrita o de la única opción razonable.>
- **Comprobar**: \<qué pruebas, cuáles de arquitectura, qué se mira al arrancar la aplicación>.
- **El guion**: \<de qué tratará>.

## Fases *(si es A en todas)*

- **F0 · las decisiones escritas** en la documentación del proyecto: \<qué documentos y qué apartados>.
- **F1 · \<la base pura, con sus pruebas primero>.**
- **F2 · \<la superficie>.**
- **F\<N> · comprobar, arrancar la aplicación y el guion.**
