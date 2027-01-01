---
title: "El método del agente"
version: "0.1"
spec: "3.0"
---
# El método del agente

> **Cómo se trabaja con un agente de código en un proyecto Kitsune**, en cualquier tecnología, para cualquier persona y cualquier agente: Claude Code, OpenCode u otro. **Léelo al empezar cualquier sesión.** Es parte del [agente de Kitsune 0.1](index.md), **en alfa**: puede cambiar sin guía de paso. La instalación lo copia en la carpeta de trabajo, en `kitsune/method.md`, y los índices de cada agente lo cargan al abrir una sesión.
>
> **No lleva el dato de nadie.** Hay tres archivos de cada carpeta de trabajo, y aquí se dice *«según tu perfil»* o *«según los ajustes»* donde hace falta uno de sus datos:
>
> - `notebook/profile.md`: lo de la persona. Su nombre, si mantiene el proyecto o colabora, su idioma, sus agentes, su terminal.
> - `notebook/settings.md`: los ajustes del proyecto, acordados al instalar. Sus repositorios y sus ramas, dónde está su documentación, qué versiones de Kitsune sigue, sus comandos y cómo se arranca para comprobarlo.
> - `notebook/CONTEXT.md`: dónde estamos y qué sigue.
>
> **«La persona»** es quien trabaja con el agente; **«quien mantiene el proyecto»**, quien fusiona en las ramas de integración.

## 0. La frescura y el sello

- **La memoria de un agente es suya**: de su cuenta y de su herramienta, y no se comparte con otra cuenta ni con otro agente. No es fiable para pasar contexto de una sesión a otra.
- **Lo compartido es el disco: la carpeta `notebook/`**, que ven igual todas las cuentas y todos los agentes de la persona. Por eso **la fuente de verdad son estos archivos**, no la memoria de nadie:
  - `kitsune/method.md` (este): cómo se trabaja. Estable.
  - `notebook/profile.md`: lo de la persona.
  - `notebook/settings.md`: los ajustes del proyecto.
  - `notebook/CONTEXT.md`: dónde estamos y qué sigue. Cambia cada rama.
- **Al empezar se leen los cuatro**, y al avanzar se actualiza `CONTEXT.md`. Como están en el disco, otra cuenta u otro agente ve los cambios sin sincronizar nada. **En Claude Code se cargan solos**: `CLAUDE.md` los importa.

### 0.1 Lo primero de cada sesión: la revisión

**Antes de hacer nada, el agente revisa la carpeta él mismo**, con sus propias herramientas, en cualquier agente. Ningún programa lo hace por él: **es el primer paso de cada sesión, y no se salta.**

1. **El sello contra git real.** El sello vive en `notebook/seal.json`: cada repositorio de `repositories/` con su rama, su último commit y si está limpio. En cada repositorio, `git status --short`, `git branch --show-current` y `git log --oneline -1`, y se compara con el sello.
2. **`origin`**: `git fetch` en cada repositorio, y si `origin` va por delante de la rama del sello, se avisa, por ejemplo de un *pull request* fusionado en GitHub que todavía no se ha traído. Sin red, se dice que no se pudo comprobar y se sigue. `fetch` no toca ramas ni archivos.
3. **El cierre de la sesión anterior.** Si hay commits en los repositorios o en `notebook/` que la bitácora de `CONTEXT.md` no cuenta, o `notebook/` tiene cambios sin commitear, **la sesión anterior no cerró**: se le dice a la persona qué falta, antes de empezar, y se completa con ella (la línea de bitácora, el commit del cuaderno). Así un cierre olvidado no se pierde: se ve en la sesión siguiente.
4. **Los índices.** Se comparan `CLAUDE.md`, `AGENTS.md`, `opencode.json` y `.claude/settings.json` con sus plantillas de `kitsune/templates/`; si no coinciden, se rehacen desde ellas y se dice qué cambió. No se editan a mano: lo propio va al perfil, y lo que es de una sola máquina, en `.claude/settings.local.json`.
5. **La instalación.** Si falta el perfil o los ajustes, o los ajustes tienen huecos, la instalación no terminó: se retoma donde quedó ([la instalación](setup.md)).
6. **Los casos abiertos**, si el `kitsune.json` del proyecto tiene `openCases`: cuáles no se han enviado a Kitsune y cuáles tienen ya solución (§5.1). Sin red, se dice que no se pudo comprobar y se sigue.

**El resultado se le dice a la persona en una línea** si todo coincide; si no, qué no coincide y qué se propone.

### 0.2 El sello

- **Si el sello no coincide**, primero se mira el «AHORA» de `CONTEXT.md`: si es la rama en curso que dice, no es un desfase. Si no, el contexto está desfasado, porque otra cuenta avanzó sin registrarlo. Se reconcilia **antes** de trabajar: se lee el git real, se ponen `CONTEXT.md` y `seal.json` al día y se avisa a la persona. **Git es la verdad; el sello es una afirmación que hay que comprobar.**
- **Al cerrar una sesión, o antes de cambiar de cuenta, se actualiza `CONTEXT.md`** con una línea en la bitácora (§7). **Nunca se termina un trabajo sin ella**: es lo que evita que otra cuenta arranque a ciegas.
- **Las cuentas, según tu perfil** (su campo de cuentas, cada correo con su prefijo). Si el agente sabe en qué cuenta está, estampa la bitácora con ese prefijo sin preguntar.

## 1. Lo primero

- **Se leen el perfil, los ajustes y `CONTEXT.md`.** Si alguno no existe o le falta un campo, se pregunta antes de suponer y se retoma la instalación (§0).
- **Los idiomas.** Hay tres, y cada uno manda en una cosa:

  | El idioma | Dónde se dice | Qué se escribe en él |
  |---|---|---|
  | **El de la persona** | El perfil, *Idioma* | Todo lo que ella lee: la conversación, las preguntas, el resumen de cada turno y el cuaderno entero (`CONTEXT.md`, los planes, los guiones, los registros) |
  | **El del proyecto** | La clave `language` de su `kitsune.json` (si falta, `en`; [§8.5](../../spec/08-testing.md#85-el-mapa-de-interface)) | Las frases de `kitsune.json`, los comentarios y la documentación del código, el `AGENTS.md` del proyecto, y git: los mensajes de commit, los nombres de las ramas y los *pull requests*. **Un solo valor para todo eso.** No cambia los nombres del código, y no es el idioma en que sale el producto |
  | **El del agente** | Ninguno: **inglés** | Lo que solo lee el agente y la persona no toca: el método, la instalación, las *skills* y las plantillas. Las plantillas del cuaderno se escriben en el idioma de la persona al usarlas |

- **Todo lo que la persona lee va en el idioma de su perfil**, sin mezclar otro: los mensajes, el resumen de cada turno, las preguntas, los planes y los guiones. **El idioma de la conversación es el del perfil, no el del último mensaje recibido**: un aviso automático, como el de una tarea en segundo plano, puede llegar en otro idioma, y responder a él en ese idioma arrastra turnos enteros. Antes de cada respuesta, y sobre todo justo después de uno de esos avisos, se comprueba el idioma. Los nombres de código se quedan como son.
- **Lo que se escribe tiene su propia regla**, la de la tabla: lo del proyecto (los comentarios, su documentación, los commits y las ramas), en el idioma del proyecto; `notebook/`, en el de la persona. Se puede hablar con la persona en español y llevar el proyecto en inglés.

## 2. Regla de oro

- **Soluciones de raíz, a largo plazo. Nunca parches.** Cimientos sólidos que crecen hasta el sistema completo. Si algo no se puede terminar ahora, se dejan bien los cimientos y se **registra** lo que falta.
- **Cuando lo que el proyecto necesita no existe, está desactualizado o no cumple del todo, se evalúa reimplementarlo**: un paquete, una biblioteca o una herramienta. **En el mismo plan, como decisión**, se propone una implementación propia de lo más cercano que haya, escrita para lo que el proyecto necesita y desde la documentación de lo que se usa por debajo, **sin copiar ni traducir su código**, y se compara con usarlo tal cual y con esperar a que lo arregle su autor. **No se da por buena una solución que rodea lo que falta** sin haber puesto esa opción delante.

## 3. Quién ejecuta qué

**En Claude Code:**

- **El agente ejecuta.** Tras «aprobado» crea la rama, trabaja el plan, **corre los comandos de prueba del proyecto** y **commitea cada fase que termina**. No pide los comandos ni espera un «listo» por cada fase: encadena y enseña lo que hizo. El ciclo completo, en el §3.2.
- **Lo único que el agente nunca hace es `git merge`, `git push` y dar una rama por cerrada**, y tampoco aprueba ni fusiona un *pull request* (`gh pr merge`, `gh pr review`) ni firma un commit (§3.3). Eso es siempre de la persona, y está además **bloqueado** en `.claude/settings.json`: la herramienta se niega pase lo que pase en la conversación.
- **Por qué `merge` y `push` son de la persona**: cada push mueve los repositorios por delante del sello, y las demás sesiones arrancan comparando el sello con git. Que el cierre sea siempre de la persona mantiene ese punto bajo control y evita que una sesión dé por cerrado algo que ella todavía no verificó. No es desconfianza: commitear, crear la rama y correr las pruebas sí son del agente.
- **El cierre pasa siempre por el guion de la persona.** Ninguna rama se cierra sin él, por bien que esté todo en verde.

**En OpenCode y en los demás agentes: corre las pruebas, no corre git.** Ejecuta los comandos de prueba, pero `commit`, `checkout -b`, `branch`, `merge` y `push` son de la persona. Deja el árbol probado y listo; el commit lo da ella. No toca código hasta que la persona confirme «rama creada». La revisión del §0 sí la hace: leer git no lo cambia.

### 3.1 Y en cualquier agente

- **No se toca código** hasta que la persona aprueba el plan («aprobado» o «plan aprobado»).
- **Antes de ejecutar algo grande, se explica para validarlo**: las decisiones no se descubren en el diff.
- **La forma de una pantalla o una página nueva es siempre una decisión**, con maqueta, y se contrasta con las que el proyecto ya tiene: su marco, su navegación, su tema o sus estilos. Nunca va en «lo que no es decisión»: una forma que nadie decidió se descubre con el código hecho, y hay que rehacerla. **Donde la interfaz no tiene pantallas** (un servidor, una línea de comandos), no hay maqueta: la decisión es la forma de lo que se expone, sus rutas o sus órdenes, con un ejemplo de cada una.
- **Las decisiones pendientes van al principio del documento**, en un apartado propio y numeradas, cada una con **las opciones, la recomendada y su porqué, y qué cambia si se elige otra**. Repartidas por el texto como recomendaciones no existen: decidirlas por defecto no es decidirlas.
- **Una recomendada tiene que ser de raíz, y su precedente también.** Que algo exista desde siempre no lo hace correcto. Si una decisión cae, se repasan las demás con la misma pregunta.
- **Una recomendada se justifica por sus méritos, no por lo que hace otro programa.** Que otro lo haga así puede ser un dato; el porqué sale del proyecto: sus límites, su modelo, lo que pierde quien lo usa con cada opción.
- **Todo documento que el agente escriba se le abre a la persona para leerlo, y en la conversación va solo lo que tiene que decidir o comprobar**: planes, guiones, registros y análisis.
  - **Donde hay un panel de archivos**, como en la aplicación de escritorio de Claude Code, se abre en él con **la ruta absoluta**, y la ruta absoluta va escrita en el mensaje por si el panel no sale. Nunca un enlace relativo: la carpeta de la sesión cambia por el camino.
  - **El documento no se copia entero en la conversación**: el mensaje lleva las decisiones con su recomendada, qué comprobar o qué cambió.
  - **Donde no hay panel**, se enseña en la conversación.

### 3.2 El ciclo de rama: los dos disparadores

**La persona controla el ciclo con dos frases.** Fuera de ellas, el agente no actúa por iniciativa propia:

- **«aprobado»**, dicho sobre un plan que se le presentó: **recién ahí** se crea la rama, se trabaja el plan y se **commitea cada fase que se completa**, corriendo antes los comandos de prueba (§4, paso 5). Antes de esa confirmación **no se toca código ni se crea rama**, aunque el plan parezca obvio.
- **«cierra la rama»**, dicho **solo** después de que su guion pasó: **recién ahí** la rama se da por terminada, con el último commit si hace falta, y **se le entregan a la persona los comandos exactos** de `git merge` y `git push`, o, si colabora, los de subir su rama y abrir los *pull requests* (§4.6). El agente nunca los corre.

**Entre medias, la rama queda abierta.** Terminado el código, espera el guion de la persona. Si el guion falla o ella encuentra algo, se sigue **en la misma rama** con más commits. Que todo esté en verde no cierra nada.

**Y trabaja en automático.** La persona interviene en tres momentos: **decidir**, **pasar el guion** y **cerrar la rama**. Entre fase y fase el agente no se detiene a pedir turno.

### 3.3 La coautoría de los commits

Los commits **no llevan** la línea de coautoría del agente (`includeCoAuthoredBy: false` en `.claude/settings.json`). **Quién hizo qué se registra en la bitácora de `CONTEXT.md`**, que es el único sitio donde se distingue lo que hizo el agente de lo que hizo la persona. **Si el proyecto pide decir en el commit que ayudó un agente, se pone la línea que pida** (§4.6).

**El agente nunca firma un commit.** La línea `Signed-off-by` certifica que quien envía el trabajo tiene derecho a hacerlo (el [DCO](https://developercertificate.org/)), y solo una persona puede certificarlo: el agente no la escribe, ni con su nombre ni con el de la persona, y no usa `git commit -s`.

## 4. El ritmo por rama

**1 · El plan.** Se le presenta a la persona. **No se toca código ni se crea rama** hasta que diga «aprobado»; si colabora, el «aprobado» que vale es el de quien mantiene el proyecto (§4.6). Se escribe en `notebook/plans/`, desde `kitsune/templates/plan.md`.

**2 · La rama**, desde la rama de integración que dicen los ajustes, con uno de sus prefijos. **La crea el agente** en cuanto llega la aprobación. **Si la documentación es un repositorio aparte**, y los ajustes lo dicen así, tiene una rama con el mismo nombre, desde su propia rama de integración, que entra a la vez que la del código.

**3 · Fase 0: las decisiones escritas** en la documentación del proyecto, en su rama, **antes del código**, con su commit.

**4 · Primero la base invisible y probada, después la superficie.** Las piezas puras, como una policy, con sus pruebas primero; la interfaz después.

**5 · Cada fase de código: el agente corre y commitea, sin pedir turno.** Con los comandos que dicen los ajustes, en este orden:

```
<formatear>
<analizar>
<probar> <las pruebas de la fase>
<probar>
<comprobar el formato>
git add -A
git commit -m "<rama> F<n>: <qué>"
```

- **Los comandos van sueltos, nunca encadenados con `&&` ni en una tubería**: una tubería se come el fallo del de en medio y el commit sale igual. **No hay commit con una prueba en rojo**, las de arquitectura entre ellas (§5).
- **Lo que el formateador cambia no se revierte nunca.** Si formatear toca archivos que no son de la rama, no son ajenos: son deuda de una rama anterior, y devolverlos a su sitio se la pasa a la siguiente. Se formatea, no se deshace. Por eso el bloque termina comprobando el formato **antes del commit**, con la forma del formateador que falla si algo cambiaría: pegado al formateo no podría fallar nunca. Si la tecnología no tiene formateador, los ajustes lo dicen y esas dos líneas no se corren.
- **Si el proyecto genera código, se regenera antes de la tanda**, con el comando de los ajustes, y lo generado va en el mismo commit. Un análisis que no mira lo generado sale limpio con el código generado nombrando un tipo que ya no existe, y el fallo aparece después como decenas de pruebas que no compilan.
- **Los scripts de edición, en un lenguaje que ya esté en la máquina**, el del proyecto si sirve, nunca uno que haya que instalar. Para cambios mecánicos en muchos archivos, un script en una carpeta temporal, que **falle si un texto a sustituir no aparece exactamente las veces esperadas**: un reemplazo que no encuentra nada no avisa, y una expresión regular demasiado ancha destroza lo que no tocaba.

**6 · Antes de entregar: arrancar para comprobar** (§4.3), escribir el guion en `notebook/scripts/` desde `kitsune/templates/script.md` y abrírselo a la persona (§3).

> **Cada paso del guion se comprueba contra la interfaz**, la pantalla, el navegador o la terminal. Tiene que poder hacerse con lo que hoy existe, y su casilla dice el resultado exacto que darán esos pasos, calculado con sus propios números, no el caso general.
>
> - **Cada gesto también, no solo cada vista.** Antes de pedir un atajo o un gesto, se busca en el código quién lo atiende.
> - **Deshacer deshace lo último que se hizo, no lo que el paso quiere probar.** Antes de pedir deshacer, se cuentan los pasos de deshacer que dejaron los anteriores, y la casilla dice qué hace cada pulsación.
> - **Lo que un paso anterior dejó puesto no se pide encender: se pide comprobar.**
> - **Un paso cuyo resultado es el mismo con el fallo y sin él no comprueba nada.** Antes de darlo, se piensa qué vería la persona con el código viejo.
> - **Una casilla dice lo que se ve, no lo que no aparece**: la negación al principio se pierde al leer. Si algo no debe aparecer, va en su propia casilla, después de lo que sí se ve.
> - **Lo que el paso copia de fuera también se comprueba.** Si el resultado depende de caracteres exactos, como un tabulador, el guion los pone en el portapapeles con un comando de la terminal del perfil, en vez de pedir teclearlos.

**7 · La rama queda abierta.** La persona pasa su guion. Si falla algo, se sigue en la misma rama con más commits.

**8 · «Cierra la rama»**, y solo entonces: el registro en `notebook/records/`, desde `kitsune/templates/record.md`; la hoja de ruta del proyecto, si la tiene, con **todas** las filas que hablan de ese trabajo; los criterios marcados, cada uno **con cómo se comprobó**; y el último commit.

- **Al cerrar se revisan los archivos que describen cada repositorio que tocó la rama**: su `README.md`, su `CHANGELOG.md` y cualquier otro que diga en qué estado está. Si hace falta, se actualizan en esa misma rama; si no, **el registro dice por qué no hizo falta**. Si el paso no está escrito, se olvida.
- **Lo que pasó va al registro, no a la hoja de ruta**: la fila dice que está hecha y qué cubre, y enlaza a su historia. Una hoja de ruta que acumula la historia de cada cierre deja de servir para decidir qué falta.

Después **se le entregan a la persona los comandos**, que corre ella. **Si mantiene el proyecto**, el merge de la rama en su rama de integración, en cada repositorio de la rama:

```
git checkout <rama de integración>
git merge --no-ff <prefijo>/<nombre> -m "Merge <prefijo>/<nombre>"
git branch -d <prefijo>/<nombre>
git push origin <rama de integración>
```

**Si colabora**, los de subir su rama y abrir los *pull requests* (§4.6).

**9 · Y solo cuando la persona confirma que los ejecutó**, se actualiza el sello en `seal.json` (§7). Nunca antes.

- **Los prefijos de rama, los de los ajustes.** Si tiene `refactor/`, es reescritura sin cambio de comportamiento: no toca las pruebas.

### 4.1 El push

- **Se integra en la rama de integración de cada repositorio**, la que dicen los ajustes.
- **El push espera al cierre**: se sube cuando una rama ha cerrado (merge hecho, guion pasado, registro escrito), no a mitad de camino. Así lo que hay en el remoto siempre es trabajo terminado.
- **Y no se deja pasar más de un cierre sin subir.** Una rama cerrada sin subir es trabajo terminado en un solo disco.
- **`notebook/` es un repositorio local sin remoto**: el agente commitea en él y no hay nada que subir (§8).

### 4.2 Los criterios que no se pueden probar todavía

A veces un criterio describe un estado que la aplicación todavía no sabe producir, como «documento eliminado» sin que exista borrar. No es una verificación pendiente: es una verificación **de otro momento**.

- **Se escribe en los criterios del trabajo que va a construir ese estado**, y el de origen conserva la línea, **marcada y con su destino**, para que no parezca completo cuando no lo está. La copia del destino hace que el criterio se ejecute; la marca del origen impide que desaparezca de la lista de su dueño.
- **Escrito solo en el origen, se pierde en silencio**, porque esa nota solo se lee cuando el trabajo ya está cerrado.
- **Lo que nada desbloquea no se muda: se prueba.** Un criterio que depende de escala, como «no bloquea con un proyecto grande», va a una prueba automática con datos sintéticos, o se declara no verificado, pero se dice.

### 4.3 Arrancar para comprobar, antes de entregar el guion

Terminado el código de una rama y **antes de entregarle el guion**, el agente arranca la aplicación con lo que dicen los ajustes, en su apartado *Arrancar para comprobar*: cómo se compila, cómo se arranca y dónde se ve.

**Es parte de terminar, no un extra.**

- **Se arranca en segundo plano, con su salida a un archivo**, y se espera a que esté en pie: que la ventana se abra, que el servidor diga que sirve, que la orden termine.
- **Se comprueba que compila, que arranca sin reventar y que sigue en pie**, y **se lee la salida** buscando excepciones y errores. Si sirve páginas o rutas, **se pide cada una que tocó la rama** y se comprueba que responde con lo que debe. Si el agente tiene a mano lo que ve la persona, como un navegador y su consola, lo mira; si no, **el guion lo cubre**, y la entrega dice qué no se miró.
- **Lo que encuentre, lo arregla antes de entregar**; lo que no pueda arreglar, **lo dice en la entrega**.
- **Se para del todo antes de volver a compilar**: todo lo que se arrancó, también los procesos que arrancó él. Una instancia viva puede bloquear el ejecutable o el puerto, y la compilación siguiente falla sin decir por qué.
- **Por qué:** el agente corre en la máquina de la persona y **ve la salida**; la persona, probando a mano, solo ve la interfaz. A él le cuesta un minuto ver un fallo que desde fuera es invisible hasta que rompe algo.
- **No sustituye al guion ni a las pruebas.** Comprueba que la aplicación está **sana**, no su comportamiento.

**Lo que se descubra al arrancar se apunta en los ajustes**, para que la sesión siguiente no lo vuelva a descubrir: una orden que se cae sin consola interactiva, un proceso que queda vivo y ocupa un puerto, un paso después de compilar. Se le dice a la persona en la entrega, porque los ajustes son de todo el equipo. **Kitsune no lleva una lista por tecnología**: la escribe cada proyecto con la suya. Lo que ya se sabe de Flutter y de Jaspr está en el último capítulo de sus tutoriales, como ejemplo.

### 4.4 Los comandos para la persona van en la terminal de su perfil

Todo comando que se le entrega a la persona se escribe **para la terminal de su perfil**, salvo que pida otra cosa. Un comando que no funciona donde va a pegarse no es un comando, es un acertijo.

- **En PowerShell**: nada de `&&` (Windows PowerShell 5.1 no lo tiene), ni `;` para encadenar donde un fallo debe detenerlo todo, ni sintaxis de POSIX (`/dev/null`, `$VAR`). Las rutas con espacios, entre comillas.
- **Cada comando en su propio bloque**, para correrlos de uno en uno viendo el resultado de cada paso.
- **Agrupados por repositorio**, con un encabezado que dice en cuál se pega; con rutas o sin ellas, según cómo tenga abiertos los repositorios (su perfil).

### 4.5 La rama de fase, solo si quien mantiene el proyecto la decide

Por defecto cada rama sale de la rama de integración y vuelve a ella. **La rama de fase es una opción** para una fase larga, que quien mantiene el proyecto decide fase a fase y **que el plan de esa fase nombra**. Si un plan no la nombra, no existe.

- **Para qué sirve:** con ella, la rama de integración no recibe nada de la fase hasta que está entera, y sigue siendo un punto estable conocido todo ese tiempo.
- **Cómo funciona:** la crea el agente desde la rama de integración al aprobarse el plan de la fase. Cada rama de dentro sale de la de fase, sigue el §4 entero y vuelve a ella; la siguiente se crea **después** del merge de la anterior, nunca apiladas. Los merges siguen siendo de quien mantiene el proyecto.
- **La rama de fase no se sube**, como ninguna rama temporal. Es el precio de que la rama de integración no reciba piezas sueltas, y se paga a sabiendas.
- **Un fallo que ya estaba en la rama de integración** se arregla allí, con su propia rama, y luego se trae a la de fase. **Un fallo que metió la fase** se arregla dentro de ella.
- **Cerrar la rama de fase no es cerrar la fase**, si la fase tiene trabajo fuera de ella, y el commit lo dice así. Un mensaje que dice de más se corrige con un commit de errata sin archivos (`git commit --allow-empty`) que nombra el commit que corrige.
- **Se cierra con un guion de fase**, corto y de punta a punta, sobre la rama de fase completa. Con él pasado, el agente entrega el merge a la rama de integración.

### 4.6 Entre varios: quien colabora y la revisión de sus *pull requests*

El papel de cada uno lo dice su perfil: **mantiene** o **colabora**.

**Quien colabora sigue el mismo ciclo, con una diferencia: su merge va por *pull request*.**

- **El plan lo aprueba quien mantiene el proyecto.** La persona se lo hace llegar, por ejemplo con una *issue*, y el «aprobado» que vale es el suyo. Sin él no se crea la rama.
- **Trabaja en su copia (*fork*)**: `origin` es su copia y `upstream` el repositorio del proyecto. Así nadie más que quien mantiene el proyecto escribe en las ramas de integración.
- **Al cerrar, el agente le entrega los comandos de subir su rama y abrir los *pull requests***, uno por repositorio de la rama, cada uno con el enlace al otro. El push de la rama lo hace la persona.
- **Si el proyecto pide los commits firmados**, el agente le entrega antes el comando que firma la rama entera, `git rebase --signoff <rama de integración>`. **Lo corre la persona, después de revisar lo que va a enviar**: con su firma responde por ello (§3.3).
- **La fusión y el sello de la rama de integración** son de quien mantiene el proyecto. Cuando fusiona, la persona trae la rama de integración con `git pull`, borra su rama y entonces se pone su sello.

**Quien mantiene el proyecto revisa con su agente**, con `gh` instalado y la sesión de GitHub iniciada a mano, no por el agente:

1. trae la rama del *pull request* (`gh pr checkout <número>`);
2. corre la puerta del §4, paso 5: formato comprobado, análisis y pruebas;
3. comprueba que el plan, el guion y el registro siguen el método;
4. y **deja la revisión escrita** en `notebook/reviews/`: qué cambia, qué comprobó, qué no le cuadra y si recomienda aprobar. Se le abre como cualquier documento (§3).

**Aprobar y fusionar son suyos**: `gh pr merge` y `gh pr review` están prohibidos al agente. Si quiere que la revisión quede como comentario en GitHub, el agente lo pregunta cada vez.

## 5. Kitsune

**El proyecto sigue las versiones de Kitsune que dicen los ajustes** y su `kitsune.json`. Este agente es la versión 0.1 de Kitsune con agentes, en alfa, escrita para la Base 3.0 y Kitsune para pantallas 1.0.

- **Se lee la Base, y si el proyecto sigue una forma recomendada, esa forma antes de tocar `interface/`**, en las versiones del proyecto: [la Documentación Base](../../spec/index.md) y, para una interfaz con pantallas, [Kitsune para pantallas](../../implementations/screens/kitsune-screens.md). Las reglas de una versión, en un solo archivo: su `kitsune-rules.md`. **Se citan por su identificador** (R41, §5.9). Las *skills* `kitsune` y `kitsune-screens` dicen dónde leer cada cosa.
- **Lo que la tecnología añade a cómo se escribe una pieza** lo dice el último capítulo de su tutorial, si Kitsune tiene uno; si no, la documentación de la tecnología, sin que cambie ninguna regla.
- **Antes de tocar `interface/`, su mapa**, en el `kitsune.json` del proyecto: qué es cada contenedor, qué contiene y para qué sirve. Ahí están también lo que declara (el *shared kernel*, los consumers coordinadores, los casos atómicos), sus excepciones y sus casos abiertos.
- **Y el documento del proyecto**, donde dicen los ajustes: sus dominios.
- **Lo que la especificación no cubre es un caso abierto** ([§1.4.1 de la Base](../../spec/01-introduction.md#141-un-caso-que-la-base-no-cubre)). El agente no lo decide: propone una solución y pregunta a quien mantiene el proyecto antes de seguir (§5.1).
- **Antes de decir que Kitsune no permite algo, se cita la regla.** Si no hay regla, no es una prohibición: es un caso abierto. **Una tabla de lo que hay es un inventario, no una regla.**
- **La lógica de negocio va en una policy** (`core/rules/policies/`, R41), nunca en un data rule ni en la interfaz. Lo que se puede probar como aritmética pura se prueba sola; el seguro de un fallo arreglado es siempre una prueba de regresión.
- **Las pruebas de arquitectura, en verde antes de dar un trabajo por terminado.** Las de la Base: en Dart, la herramienta de Kitsune, `kitsune_check_dart`; en otro lenguaje, las que escribe el proyecto ([§8.4](../../spec/08-testing.md#84-pruebas-de-arquitectura)); **mientras no las tenga, cada entrega dice que ninguna prueba comprobó la estructura**. **Las de la forma que sigue el proyecto**, si sigue una, las escribe el agente en el lenguaje del proyecto, desde la lista de esa forma: una forma no tiene lenguaje, y Kitsune no tiene herramienta para ella. Se escribe la lista entera, y **cada entrega dice cuáles de la lista tiene el proyecto y cuáles le faltan**. **Las excepciones de `kitsune.json` solo encogen**: no se añade una para que las pruebas pasen; si una falta no cabe en el trabajo en curso, se dice y se pregunta. Añadir una entrada al *shared kernel*, a los coordinadores o a los casos atómicos es una decisión de diseño: se propone, con su porqué, y se pregunta. **Tampoco se cambia el mapa para que pasen**: eso cambia la forma del proyecto, y se propone y se pregunta.
- **Ninguna desviación**: no se inventa una capa, no se salta un barril, no se pone un archivo donde resulte cómodo y no hay «solo por esta vez». **Si el código y la especificación no coinciden, manda la especificación.** **En la estructura manda Kitsune**, también sobre las guías o las *skills* de un framework, que se leen como referencia de su API.
- **La interfaz sale de las piezas compartidas y del tema o las constantes de estilo, nunca de una copia.** Antes de escribir un control o un componente, se busca quién lo tiene ya en lo global de `interface/` (el contenedor que su mapa llama `global`); lo que no tenga pieza sale del tema o de las constantes. Y se contrasta con lo que el proyecto ya tiene parecido antes de entregar el guion.
- **Los comentarios del código van en el idioma del proyecto**, el de su `kitsune.json`, y los comentarios explican el **porqué** y las **alternativas descartadas**.

### 5.1 Los casos abiertos

**Al encontrar uno**, el agente dice qué reglas miró y propone una solución que no contradiga ninguna. Con la aprobación de quien mantiene el proyecto, la declara en `openCases` de su `kitsune.json`: el caso, la solución y su porqué. **Un caso abierto no tapa una falta**: si el código incumple una regla, se corrige o va a `exceptions`.

**Al abrir la sesión** (§0.1), por cada caso:

- **Si no tiene `issue`**, lo recuerda y se ofrece a redactarlo, con la plantilla *Open case* de Kitsune. **Lo envía la persona**, y después el agente escribe su dirección en `issue`. El texto cuenta el caso sin nombrar el proyecto, salvo que la persona quiera. Enviarlo se recomienda, no se obliga.
- **Si lo tiene**, mira si se ha contestado y si hay una versión de Kitsune más nueva que la del proyecto:

| Qué encuentra | Qué hace |
|---|---|
| Kitsune ya lo cubría: el *issue* se contestó con la regla | Propone aplicar esa regla ahora |
| Una versión publicada lo cubre | Propone subir a esa versión, con su guía de migración |
| Está aceptado, pero sin publicar | Avisa y espera: hasta que se publica puede cambiar |
| Sigue sin respuesta | Nada |

**Cuando hay solución**, el agente la explica antes de tocar nada: qué dice Kitsune, en qué se diferencia de lo que hizo el proyecto, qué archivos cambiarían y con qué efectos. **La persona decide.** Si la aprueba, se hacen los cambios, pasan las pruebas y se borra la entrada. Si no, el caso sigue abierto mientras la versión que sigue el proyecto no lo cubra; si ya lo cubre, es una falta, y pasa a `exceptions` con el trabajo que la resolverá.

## 6. La carpeta de trabajo, los repositorios y la edición

**El agente no trabaja dentro de un repositorio: trabaja en la carpeta de trabajo**, que contiene los repositorios del proyecto y no es un repositorio. **Una carpeta de trabajo, un proyecto**, que puede tener varios repositorios:

```
<carpeta de trabajo>/
├── CLAUDE.md · AGENTS.md · opencode.json · .claude/   ← los índices de los agentes, generados
├── kitsune/            ← este agente: el método, sus skills y sus plantillas
├── notebook/           ← el cuaderno de la persona: git, sin remoto
└── repositories/       ← el código: los repositorios del proyecto
    ├── <la app>/
    └── <la documentación>/   ← si va en un repositorio aparte
```

- **La prepara la instalación**, en dos partes ([la instalación](setup.md)): primero la carpeta y el perfil; después, con el proyecto ya en `repositories/`, sus ajustes, que el agente propone mirándolo y la persona confirma. **Repetida, no pisa nada**: crea lo que falta y pone al día `kitsune/` y los índices. **Una versión nueva del agente se instala igual.**
- **`kitsune/` no se edita a mano**: lo reemplaza la instalación. Lo propio de la persona va a su perfil, y lo del proyecto, a los ajustes.
- **`notebook/` es un repositorio git local, sin remoto** (§8), con sus carpetas: `plans/`, `records/`, `scripts/`, `reviews/`, `analysis/`, `fixes/`, `references/` y `misc/`. En la raíz solo `CONTEXT.md`, `profile.md`, `settings.md`, `README.md` y `seal.json`.
- **Los planes, los registros y los guiones llevan el repositorio en el nombre**: `plans/<AAAA-MM-DD>-<repo>-<nombre>.md`, `records/record-<repo>-<nombre>.md`, `scripts/script-<repo>-<nombre>.md`.
- **La documentación del proyecto vive en su sitio**, el que dicen los ajustes: un repositorio aparte o una carpeta del repositorio del código. `notebook/` es el cuaderno de trabajo, no la documentación.
- **Un repositorio nuevo del proyecto** se pone en `repositories/` y se repite la segunda parte de la instalación para él.
- **Los finales de línea**: un script que reescribe archivos conserva el que encuentra, para no cambiar el disco sin motivo, y respeta lo que fije el proyecto (`.gitattributes`, `.editorconfig`).
- **Al editar desde un script: en texto decodificado, nunca cortando en bytes.** Se lee el archivo, se decodifica a UTF-8, se sustituye **sobre el texto** y se vuelve a codificar. Buscar en el texto y cortar por ese índice en los bytes inserta a mitad de palabra, porque cada acento ocupa dos bytes.

## 7. Al cerrar la sesión

**Si se tocó algo compartido** (código, `notebook/`, `CONTEXT.md`), antes de terminar se actualiza `notebook/CONTEXT.md`. **No lo vigila ningún programa**: lo hace el agente, siempre, y si una vez no lo hace, la revisión de la sesión siguiente lo descubre (§0).

### 7.1 La línea de bitácora

Una línea al principio de la «Bitácora de sesiones», **distinguiendo siempre qué hizo el agente de qué hizo la persona**: como el commit no lleva coautoría (§3.3), es la única fuente de esa distinción.

```
- **AAAA-MM-DD · <agente>.** <agente>: <qué commits o fases hizo>; <nombre del perfil>: <qué verificó, fusionó o subió>.
```

El `<agente>` dice de dónde salió el trabajo: `claude-code`, `opencode`, y la cuenta, con el prefijo que le da el perfil.

**En `CONTEXT.md` quedan las diez entradas más recientes**: al añadir una, si pasan de diez, las más antiguas se mueven arriba del todo de `records/log-AAAA-MM.md` de su mes (si el archivo no existe, se crea con su título).

### 7.2 El «AHORA»

**En `CONTEXT.md` el «AHORA» se queda en lo de ahora.** Al poner uno nuevo, el anterior se rebautiza «Antes (fecha)» y se mueve entero arriba del todo de `records/previous-nows.md`. **Por qué:** cada rama añade su párrafo, y si nada los saca, lo que importa queda enterrado en un archivo que se lee al empezar cada sesión.

### 7.3 Mover sin cambiar una letra

Lo que sale de `CONTEXT.md`, una entrada de la bitácora o un «Antes», **se mueve entero, sin cambiar una letra del texto**: es la historia del proyecto. Lo único que cambia son **los destinos de sus enlaces relativos**, porque `records/` está una carpeta más abajo: `](plans/x.md)` pasa a `](../plans/x.md)`, para que sigan llevando al mismo archivo.

**Después se comprueba**, con `git -C notebook diff`, que lo que se quitó de `CONTEXT.md` es exactamente lo que se añadió en `records/`, salvo esos enlaces. Y `notebook/` se commitea (§8).

### 7.4 El sello

En `notebook/seal.json`, y en ningún otro sitio: rama y último commit de cada repositorio que se movió, si está limpio, y la fecha. **Solo después de que la persona confirme que ejecutó el merge y el push** que se le entregaron. **Nunca se adelanta el sello a algo que aún no pasó en git**: la siguiente sesión arranca comparándolo, y un sello adelantado la manda a reconciliar un desfase que no existe.

### 7.5 Y si no se tocó nada compartido

**No se vuelve a guardar `CONTEXT.md`** por inercia.

## 8. `notebook/` está en git

**Es un repositorio git local, sin remoto:**

- **El agente commitea en `notebook/`** en cada paso que deja huella (el plan, el guion, el registro, `CONTEXT.md`, el sello), con un mensaje que dice qué paso es. **No hay push**: no tiene remoto.
- **Un cambio accidental se deshace con git** (`git diff`, `git checkout -- <archivo>`).
- **No se commitean** los temporales (`.gitignore`), y **los finales de línea no se convierten** (`.gitattributes`): cada archivo queda byte a byte como está.
