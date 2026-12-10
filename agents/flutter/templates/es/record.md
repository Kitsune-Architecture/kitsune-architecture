# Registro · `<prefijo>/<nombre-de-la-rama>`

**Fecha:** \<AAAA-MM-DD>. **Desde:** `<repo>` `<rama de integración>` `<commit>`. **Plan:** `plans/<archivo>.md`, **aprobado con \<lo elegido>**. **Guion:** `scripts/script-<repo>-<nombre>.md`, \<N> pasos, **pasado por la persona**.

> **Plantilla de un registro.** Se escribe **al cerrar la rama**, cuando la persona dice «cierra la
> rama» y antes de entregar los comandos de merge (el método, §4, paso 8). Se copia a
> `notebook/records/record-<repo>-<nombre>.md`. Se borra este recuadro.

---

## Qué pasaba

\<El problema o la falta, como estaba antes de la rama.>

## Lo que se decidió

- \<Cada decisión del plan, con lo que se eligió y, si lo dijo, su porqué en sus palabras.>
- \<Lo que se decidió por el camino, fuera del plan.>

## Qué se hizo

| Fase | Repo | Commit | Qué |
|---|---|---|---|
| F0 | `<repo>` | `<commit>` | \<Las decisiones escritas> |
| F1 | `<repo>` | `<commit>` | \<…> |

**Comprobado:**
- \<Pruebas: cuántas, con las de arquitectura; el analizador.>
- \<La aplicación arrancada: qué dijo la consola.>
- \<Los criterios marcados, cada uno con la prueba y el paso del guion que lo comprueban.>
- \<El guion, pasado por la persona, y en cuántas vueltas.>

**README y CHANGELOG**: \<qué se actualizó en cada repositorio que tocó la rama, o por qué no hizo falta (el método, §4, paso 8)>.

## Lo que se corrigió por el camino

- \<Lo que salió distinto del plan o lo que destapó el guion, y cómo se arregló.>

## Lo que queda

- \<Lo que no se hizo, con su sitio: su fila, o el documento que lo construirá.>

## La lección

\<Una sola, la que valga para las ramas que vienen.>
