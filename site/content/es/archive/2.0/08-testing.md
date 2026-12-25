---
title: "8. Testing"
---
# 8. Testing

Kitsune está diseñada para ser testeable: la inversión de dependencias y los contratos hacen que sustituir una implementación sea trivial. Este capítulo define dónde viven los tests, cómo se relacionan con la regla del barrel y qué dobles de prueba reconoce la arquitectura.

## 8.1 Ubicación de los tests

Los tests viven en una carpeta propia en la raíz del paquete, hermana del código de producción y fuera de las tres capas. Esa carpeta se declara explícitamente como zona no contenedora: está exenta de la jerarquía de Kitsune y solo espeja la estructura del código de producción para facilitar la navegación.

No se crea una capa de tests dentro del código de producción. Hacerlo metería el código de prueba en el empaquetado final y arrastraría sus dependencias al grafo de producción, además de contradecir la convención de la mayoría de ecosistemas.

```text
raiz/
├── lib/  (o el directorio de código de producción)
│   ├── configs/
│   ├── core/
│   └── interface/
└── test/                        ← zona no contenedora, fuera de la jerarquía
    └── core/
        └── services/
            └── tasks/
                └── tasks_service_use_test.dart   ← espeja la ruta de producción
```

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
