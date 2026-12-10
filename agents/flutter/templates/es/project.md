# El proyecto

> **Lo que se acordó del proyecto al preparar la carpeta.** Lo leen el agente y sus herramientas, y
> el método dice *«según el proyecto»* donde hace falta uno de estos datos. En un equipo es igual para
> todos: quien mantiene el proyecto puede guardarlo en la documentación, y el setup lo toma de ahí
> (`--proyecto <ruta>`). Se cambia a mano cuando cambie algo; el setup no lo vuelve a tocar.

- **Proyecto:** {project}
- **Kitsune:** {spec}
- **Kitsune para Flutter:** {implementation}
- **Documentación:** {documentation}
- **Documento de Kitsune:** {kitsune_document}
- **Ramas gemelas:** {twin_branches}
- **Comando de Flutter:** {flutter}
- **Plataforma:** {platform}
- **Prefijos de rama:** {prefixes}
- **Idioma del código:** {code_language}
- **Idioma del cuaderno y de los commits:** {notebook_language}

## Los repositorios

Cada uno, una carpeta de la carpeta de trabajo, con su tipo (`app`, `docs` u `otro`), su rama de
integración y de dónde se clona:

{repositories}

## Los comandos

Los del §4, paso 5, del método, con el comando de Flutter de arriba:

```
{dart} format .
{dart} analyze
{flutter} test
{dart} format --output=none --set-exit-if-changed .
{flutter} run -d {platform}
```

## Qué significa cada campo

- **Documentación**: un repositorio de la lista, o una carpeta dentro de la app.
- **Documento de Kitsune**: el que explica cómo aplica Kitsune este proyecto (sus dominios, el reparto
  de su `interface/`, lo que declara y sus casos abiertos), con su ruta desde la carpeta de trabajo.
- **Ramas gemelas**: `sí` si la documentación es un repositorio aparte y cada rama tiene su gemela,
  con el mismo nombre, en ella (el método, §4, paso 2).
- **Comando de Flutter**: `flutter`, o `fvm flutter` si el proyecto fija su versión con `fvm`.
