---
title: "8. Testing"
---
# 8. Testing

Kitsune está diseñada para ser testeable: la inversión de dependencias y los contratos hacen que sustituir una implementación sea trivial. Este capítulo define dónde viven los tests, cómo se relacionan con la regla del barrel y qué dobles de prueba reconoce la arquitectura.

## 8.1 Ubicación de los tests

Los tests viven en una carpeta propia en la raíz del paquete, hermana del código de producción y fuera de las tres capas. Esa carpeta se declara explícitamente como zona no contenedora: está exenta de la jerarquía de Kitsune y solo espeja la estructura del código de producción para facilitar la navegación.

No se crea una capa de tests dentro del código de producción. Hacerlo metería el código de prueba en el empaquetado final y arrastraría sus dependencias al grafo de producción, además de contradecir la convención de la mayoría de ecosistemas.

**El ejemplo es de un proyecto Dart**: el código de producción en `lib/`, los tests en `test/` y el sufijo `_test.dart`. Cada lenguaje tiene su propia convención para la carpeta de tests y el nombre de sus archivos, y se sigue la suya; lo que no cambia es que la zona de tests espeja la ruta de producción.

```text
raiz/
├── lib/  (o el directorio de código de producción)
│   ├── configs/
│   ├── core/
│   └── interface/
└── test/                        ← zona no contenedora, fuera de la jerarquía
    └── core/
        └── uses/
            └── services/
                └── tasks/
                    └── tasks_service_use_test.dart   ← espeja core/uses/services/tasks/
```

**El espejo tiene una excepción declarada: las pruebas de arquitectura** (§8.4). Recorren todo el código de producción y no espejan ningún contenedor, así que **viven en una carpeta propia de la zona de tests, fuera del espejo y exenta de la jerarquía**, igual que la zona de tests en su conjunto.

## 8.2 El barrel y los tests

El barrel gobierna el acoplamiento entre contenedores de producción. De ese propósito se derivan dos permisos acotados para los tests, que no debilitan la regla general.

- Un test puede importar en caja blanca los elementos internos del único contenedor que está probando.
- Debe consumir cualquier otro contenedor únicamente a través de su barrel, exactamente igual que el código de producción.

Esta excepción es validable de forma automática: al espejar la ruta, una herramienta puede deducir cuál es el contenedor bajo prueba y permitir sus internos solo a ese test, marcando cualquier acceso a internos de otros contenedores. En la práctica muchos elementos ya son alcanzables por barrel porque el flujo lo exige, de modo que la caja blanca solo hace falta para lo verdaderamente privado.

> [!NOTE]
>
> **Regla del barrel en tests**
>
> El test del contenedor X  → puede acceder a los internos de X.
>
> Ese mismo test           → accede a cualquier otro contenedor solo por su barrel.
>
> El propósito del barrel es gobernar el acoplamiento de producción.
>
> Los tests no forman parte de ese grafo, por eso la excepción es legítima y acotada.

## 8.3 Dobles de prueba

Los dobles de prueba de un service rule son ciudadanos de primera clase de la arquitectura: implementan el contrato, viven en la zona de tests y se inyectan en el lugar donde el injection pondría la implementación real. Sirven para probar **interface/** y la coordinación de **logic/** sin ejecutar **core/**.

Para probar un service use contra un recurso real de infraestructura, la recomendación es usar una instancia efímera en memoria de ese recurso e inyectarla antes de construir el service. Esto exige que la infraestructura ofrezca un punto de sustitución para pruebas, incluso cuando en producción se acceda a ella de forma centralizada.

| Qué se prueba | Con qué se sustituye |
|---|---|
| logic/ y el punto de entrada | Un doble del consumer o del service rule, inyectado en lugar del real. |
| El consumer | Un doble del service rule. |
| El service use | El recurso real en una instancia efímera en memoria, inyectado en la infraestructura. |
| El adapter y el origin | Se prueban directamente, ya que son transformaciones puras sin dependencias. |
| La policy rule | Nada: se prueba directamente, como el adapter. Es una regla pura sin dependencias. |

## 8.4 Pruebas de arquitectura

Las reglas de dependencia y de estructura **se verifican con pruebas** que recorren el código de producción, en la zona de tests. Son verificables estáticamente:

- **Estructura**: R7, R8 y R10 (`container/` y barriles).
- **Dependencias**: R12, R13, R14, R16, R21, R34, R38, R42, R43, R44 y R47 (qué importa a qué y dónde se instancia qué).
- **El shared kernel**: **la lista de dominios declarados como kernel**, cada uno con su porqué, que R38 y R43 dejan importar; y que un dominio del kernel **no conoce a ninguno que no lo sea**.
- **La coordinación**: **la lista de pares declarados** (qué consumer coordinador, o qué caso atómico, usa qué dominio), **sin ciclos**, y **que cada comprobante solo lo construya su dominio** (R48, R49).
- **El mensaje de un fallo**: **interface/ no lee el mensaje de un fallo**; **un fallo de core/ no lleva texto escrito**, ni una frase ni el texto de una excepción, propia o ajena; y **core/ no tiene literales en el idioma de quien lo usa fuera de una lista declarada**, cada entrada con su porqué: el contenido que se crea en el proyecto, que lleva el idioma del proyecto y no el de la interfaz, y lo que no es una frase. **Con la segunda comprobación sola, una frase vuelve por otro camino**: una policy que devuelve por qué algo no vale.

**Cómo se escriben lo pone el lenguaje**: un análisis de importaciones, una regla de linter o una prueba que recorre el árbol de archivos. Lo que la Base fija es **qué** se comprueba, no con qué.

**Dónde viven**: en una carpeta propia de la zona de tests, **fuera del espejo** del §8.1; en un proyecto Dart, `test/architecture/`. El espejo existe para navegar, y una prueba que recorre todo el código de producción no espeja ningún contenedor: repartirla obligaría a partir en trozos las reglas que miran dos capas a la vez, como R12 o R13.

**Un proyecto que adopta Kitsune con código previo puede nacer con una lista de excepciones**, sus incumplimientos conocidos, que **solo puede vaciarse**: una excepción nueva hace fallar las pruebas.

**Cada regla se traduce a lo que la implementación puede ver.** La Base dice qué está prohibido; la prueba tiene que decir **cómo se reconoce** en ese lenguaje y ese framework. Vale también para el §4.4, *«interface/ nunca contiene lógica de negocio»*: cada implementación escribe qué forma tiene ahí esa lógica (por ejemplo, construir o transformar un data rule del dominio desde la interfaz), y la prueba la busca. **Una regla sin traducción no la vigila nadie.**

**Una falta que no cabe en el trabajo en curso se declara, no se esconde.** Entra en la lista de excepciones, archivo por archivo, **con el trabajo que la resolverá escrito al lado**, y la lista sigue sin poder crecer por otra vía. No es una desviación: tiene un destino y una prueba que impide que crezca.
