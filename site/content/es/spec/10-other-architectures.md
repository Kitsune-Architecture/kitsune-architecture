---
title: "Kitsune frente a otras arquitecturas"
---
*Anexos · Anexo A*

# Kitsune frente a otras arquitecturas

Kitsune no nace de cero: toma ideas de arquitecturas muy conocidas y deja fuera otras a propósito. Este anexo cuenta, para cada una, cómo trabaja, qué la hace buena, dónde se queda corta y qué toma Kitsune de ella. Al final, una tabla traduce los nombres de Kitsune a los que quizá ya conoces.

## 1. Arquitectura en capas

**Cómo trabaja.** Divide la aplicación en capas apiladas, normalmente presentación, negocio y datos. Cada capa solo llama a la de debajo.

**Ventajas.** Es fácil de entender y de enseñar, y separa lo que se ve de lo que se guarda.

**Desventajas.** El negocio depende de la capa de datos, así que cambiar la base de datos toca las reglas del negocio. Y no dice cómo ordenar el interior de cada capa: con el tiempo, cada una se vuelve una carpeta enorme.

**Qué toma Kitsune.** Pocas zonas con una dirección de dependencia clara: configs/, core/ e interface/ (§4). Pero dentro de core/ el negocio no depende de los datos: los contratos viven en rules/, y lo concreto en uses/ e infra/.

## 2. MVC y MVVM

**Cómo trabajan.** Son patrones de la interfaz. MVC separa el modelo (los datos), la vista (lo que se ve) y el controlador (lo que responde a la persona). MVVM cambia el controlador por un view model, que prepara el estado que la vista muestra.

**Ventajas.** Sacan de la vista la lógica de la pantalla, y la vista queda simple y fácil de cambiar.

**Desventajas.** Solo ordenan la interfaz. El modelo suele acabar mezclando reglas del negocio, acceso a datos y llamadas a la red, y el controlador o el view model crece hasta hacerlo todo.

**Qué toma Kitsune.** La separación entre la vista y quien la coordina: es la lógica de interface/, que en un frontend también mantiene el estado (§4.4). Pero el negocio no vive en la interfaz: está en core/, y la lógica solo lo alcanza a través de los consumers (R13).

## 3. Clean Architecture

**Cómo trabaja.** Dibuja círculos concéntricos: en el centro las entidades, alrededor los casos de uso, después los adaptadores, y fuera los frameworks y la base de datos. Su regla de dependencia dice que el código solo apunta hacia dentro: el centro no conoce a nadie.

**Ventajas.** El negocio no depende del framework ni de la base de datos, se prueba sin ellos, y la tecnología se puede cambiar sin tocarlo.

**Desventajas.** Dice qué depende de qué, pero no dónde va cada archivo ni cómo se llama, así que dos equipos que la siguen acaban con árboles muy distintos. Y pide muchas piezas (interfaces, modelos y conversores en cada capa) que en un proyecto pequeño pesan.

**Qué toma Kitsune.** La regla de dependencia: core/ no conoce a interface/ (R12), y el consumer depende del contrato, nunca de su implementación (R15). Y añade lo que Clean deja abierto: dónde vive cada pieza y cómo se llama, de una forma que una prueba puede comprobar (§3, §6 y §8.4).

## 4. Arquitectura hexagonal

**Cómo trabaja.** También se llama de puertos y adaptadores. El núcleo de la aplicación se comunica con el exterior solo a través de puertos, que son interfaces. Los adaptadores los implementan: unos llevan al núcleo lo que llega de fuera (una pantalla, una API), y otros lo conectan con lo que necesita (la base de datos, otro servicio).

**Ventajas.** El núcleo se puede probar entero cambiando los adaptadores por dobles, y cada tecnología externa queda encerrada en su adaptador.

**Desventajas.** Un puerto por cada cosa externa multiplica las interfaces, y su vocabulario (puertos primarios y secundarios, adaptadores que conducen y que son conducidos) cuesta. Tampoco dice cómo ordenar las carpetas.

**Qué toma Kitsune.** Los service rules son puertos: el contrato que el consumer usa y que el service use implementa. Deja fuera los puertos hacia la infraestructura: uses/ depende directamente de infra/, porque infra/ ya es la única pieza que habla con el exterior.

## 5. Diseño guiado por el dominio (DDD)

**Cómo trabaja.** Más que una estructura de carpetas, es una forma de modelar. El código usa el lenguaje del negocio, el sistema se parte en contextos con límites claros, y cada contexto tiene sus entidades, sus objetos de valor y sus reglas.

**Ventajas.** El código se parece al negocio, y los límites entre contextos evitan que un cambio en una parte rompa otra.

**Desventajas.** Tiene muchos conceptos (agregados, repositorios, eventos de dominio, contextos acotados…) y cuesta aplicarlo bien. En un proyecto sencillo, su ceremonia no compensa.

**Qué toma Kitsune.** El dominio como unidad, el aislamiento entre dominios con la referencia por identificador, el shared kernel acotado (§5.10) y las reglas de negocio puras, que son las policies. Deja fuera los eventos de dominio.

## 6. Organización por funcionalidad

**Cómo trabaja.** En lugar de agrupar por tipo técnico (todos los controladores juntos, todos los modelos juntos), agrupa por funcionalidad: todo lo de «tareas» en una carpeta, todo lo de «pagos» en otra. También se la conoce como *feature-first* o cortes verticales.

**Ventajas.** Lo que cambia junto está junto, y una funcionalidad nueva es una carpeta nueva.

**Desventajas.** Lo común a varias funcionalidades no tiene un sitio claro, y cada carpeta puede acabar ordenada a su manera. Si nada lo impide, una funcionalidad usa las piezas internas de otra.

**Qué toma Kitsune.** El Dominio: cada tema del negocio tiene su contenedor. Pero el dominio vive dentro de cada estructura (core/rules/services/tasks/, core/uses/services/tasks/…), y no al revés, de modo que todas las piezas del mismo tipo están ordenadas igual. Los barriles impiden usar las piezas internas de otro (§3).

## 7. CQRS y la arquitectura por eventos

**Cómo trabajan.** CQRS separa las operaciones que cambian datos (comandos) de las que los leen (consultas), a veces con un modelo distinto para cada una. La arquitectura por eventos comunica las partes publicando hechos («se creó una tarea») a los que otras partes se suscriben.

**Ventajas.** Las lecturas y las escrituras se optimizan por separado, y las partes quedan muy desacopladas: quien publica no sabe quién escucha.

**Desventajas.** Más modelos y más infraestructura. Con eventos, además, el flujo deja de verse en el código: para saber qué pasa cuando se crea una tarea hay que buscar a todos los suscriptores, y los fallos aparecen tarde y lejos de su causa.

**Qué toma Kitsune.** De CQRS, una parte: una lectura no produce efectos persistentes (R46), y los datos de otro dominio se leen con un modelo de lectura propio (R44). Pero un mismo dominio no separa su modelo de escritura del de lectura. Los eventos los deja fuera a propósito: prefiere la coordinación explícita, en la lógica de interface/ o en un consumer coordinador (§5.8).

## 8. Y Kitsune, ¿qué cuesta?

Kitsune también tiene desventajas, y conviene conocerlas:

- **Más archivos.** Lo que llega de una fuente pasa por su origin, su adapter y su data rule, y cada contenedor tiene su barril. En una app de tres pantallas, es más estructura de la que hace falta.
- **Nombres largos.** Un nombre lleva la cadena completa de su posición (`reader_tasks_service_use`). Se escribe más, a cambio de que el nombre diga dónde vive la pieza.
- **Una curva de entrada.** Hay que aprender los tipos de contenedor, los elementos y sus reglas antes de escribir con soltura.

Lo que da a cambio es justo lo que les falta a las demás: dónde va cada cosa y cómo se llama está decidido, es igual en todos los proyectos y una prueba lo comprueba.

## 9. En resumen

- **Adopta**: los errores tipados, el vocabulario de puertos para los service rules, el tipo Result como retorno universal, el aislamiento entre contextos mediante referencia por identificador, las reglas de negocio puras separadas del caso de uso y el shared kernel acotado.
- **Deja fuera, a propósito**: los eventos de dominio y el bus de eventos, porque prefiere la coordinación explícita, en la lógica de interface/ o en un consumer coordinador con nombre propio; y los puertos de infraestructura del hexagonal completo, porque mantiene la dependencia directa de uses/ hacia infra/.
- **Formaliza solo en parte** la separación entre comandos y consultas: una lectura no produce efectos persistentes (R46) y los datos de otro dominio se leen con un modelo de lectura propio (R44), pero un mismo dominio no separa su modelo de escritura del de lectura.

## 10. Tabla de equivalencias

Para quien ya conoce esas arquitecturas, cada nombre de Kitsune y su equivalente más cercano:

| Kitsune | Equivalente conocido |
|---|---|
| rules/services/ | Ports (Hexagonal) o boundaries (Clean Architecture) |
| rules/data/ | Entities (Clean Architecture) o modelos de dominio |
| rules/responses/ | Result o Either, con taxonomía de errores tipada |
| uses/ (services, origins, adapters) | Capa de aplicación: casos de uso y mappers |
| infra/ | Infrastructure o adaptadores secundarios |
| interface/ | Presentation o Delivery: adaptadores primarios |
| consumer | Facade, Interactor o Input port |
| injection | Composition root |
| La lógica de interface/ | Coordinación de aplicación y estado de presentación |
| ResponseRule\<T> | Result o Either |
| Operación continua | Flujos reactivos o casos de uso observables |
| origin | DTO específico de una fuente |
| adapter | Mapper o capa anticorrupción |
| presenter | DTO de salida o Presenter |
| Referencia por identificador | Aislamiento entre bounded contexts (DDD) |
| rules/policies/ | Domain services o specifications (DDD) |
| Consumer coordinador | Application service que orquesta varios casos de uso |
| Shared kernel | Shared kernel (DDD) |
| Modelo de lectura | Read model (CQRS), aplicado entre dominios |
| Comprobante | Tipo testigo: un valor que solo existe si algo ocurrió antes |
| Compensación | Acción compensatoria de una saga |
| Clave de un fallo | Código de error de dominio, traducido en la presentación (i18n) |
