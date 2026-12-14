# MarkD

Un espacio para tus palabras. MarkD es un lector y editor Markdown nativo para macOS, construido con SwiftUI y AppKit.

**[Descargar MarkD 1.0.2 para Apple Silicon](https://github.com/JAndresVC/MarkD-macOS/releases/download/v1.0.2/MarkD-1.0.2-build29-Notarized.dmg)** · [Sitio web de MarkD](https://jandresvc.github.io/MarkD-macOS/)

Abre el DMG y arrastra MarkD a Aplicaciones. El instalador estable de la build 29 está firmado con Developer ID y notarizado por Apple. [Notas de la versión y SHA-256](https://github.com/JAndresVC/MarkD-macOS/releases/tag/v1.0.2)

![Markdown con formato en Vista previa](docs/screenshots/preview.jpg)

## Qué puedes hacer

- Escribir en Editar, leer con formato en Vista previa y consultar la fuente en RAW, de solo lectura.
- Recorrer los encabezados desde el esquema lateral.
- Buscar con resaltado, contador y navegación entre coincidencias.
- Usar varias ventanas y el guardado, Undo y Redo nativos de macOS.
- Elegir entre seis temas: Light, Dark, Sepia, Solarized Light, Solarized Dark y Dracula.
- Usar la app en español, inglés, catalán o japonés, o seguir el idioma del sistema.
- Crear documentos, abrir archivos y consultar la guía Markdown desde la bienvenida.
- Recuperar borradores de documentos con o sin nombre y abrirlos como copia.

![Edición del documento de ejemplo](docs/screenshots/editor.jpg)

Las capturas corresponden a Beta 9 y usan un documento sintético.

## Markdown y archivos

Abre archivos `.md`, `.markdown` y texto plano. Lee y guarda UTF-8 preservando el BOM, Unicode y saltos de línea; rechaza bytes inválidos sin repararlos silenciosamente. No convierte automáticamente otras codificaciones.

La Vista previa admite encabezados ATX y Setext, párrafos, citas, listas básicas, divisores, bloques de código y formato inline. Tablas, imágenes, listas de tareas y notas al pie todavía no están implementadas; no se declara compatibilidad completa con CommonMark o GFM.

El editor y la Vista previa usan componentes nativos. Las listas grandes se muestran bajo demanda. Abrir desde la bienvenida usa el flujo nativo de documentos de macOS para conservar el acceso necesario al guardar y preservar versiones.

El autoguardado nativo tiene un intervalo mínimo de un segundo. Tras una interrupción, MarkD ofrece los borradores disponibles. También se pueden consultar en **Archivo → Recuperar borradores…**. **Abrir copia** crea un documento nuevo y conserva el original.

Si tienes la 1.0, descarga el DMG una vez y arrastra MarkD a Aplicaciones. Desde la 1.0.1, usa **MarkD → Buscar actualizaciones…** para consultar el [catálogo estable de Sparkle](https://jandresvc.github.io/MarkD-macOS/stable/appcast.xml). La consulta es manual. Si tienes la 1.0.1, elige instalar la actualización y reiniciar MarkD. Tus documentos siguen disponibles en Recientes. Las versiones piloto usan otro catálogo.

## Mantenimiento y próximos pasos

- **1.0.2 estable** · La búsqueda en listas largas de Vista previa reutiliza los resultados de cada fila y calcula sus marcadores bajo demanda.
- **1.1 en desarrollo** · Tablas, imágenes locales y tareas interactivas en Vista previa. Probarlas con documentos largos, navegación por teclado y el selector de modos de macOS 27.

## Requisitos

- Mac con Apple Silicon y macOS 26.4 o posterior para instalar la descarga.
- Xcode 27 con SDK macOS 27 para compilar el código.

La compilación y las pruebas de la 1.0.2 se realizaron en macOS 27.3 con Xcode 27.2 sobre Apple Silicon. La ejecución en macOS 26.4 sigue pendiente.

## Compilar y abrir

Abre `MarkD.xcodeproj` en Xcode, selecciona el esquema MarkD y ejecuta sobre tu Mac.

También puedes hacer doble clic en `Abrir MarkD.command` o ejecutar desde la raíz:

```bash
./Abrir\ MarkD.command
```

La primera ejecución compila y abre la app. Si MarkD ya está abierta, el iniciador la lleva al frente para conservar los documentos abiertos.

Para recompilar desde la entrada de desarrollo:

```bash
./script/build_and_run.sh
```

Esta entrada solicita el cierre normal de MarkD antes de recompilar y cancela la operación si la app sigue esperando que guardes un documento.

## Atajos

| Acción | Atajo |
| --- | --- |
| Editar / Vista previa / RAW | ⌘1 / ⌘2 / ⌘3 |
| Buscar | ⌘F |
| Siguiente / anterior coincidencia | ⌘G / ⇧⌘G |
| Guardar | ⌘S |

## Límites conocidos

- **Una interrupción puede perder la edición más reciente si la app aún no ha escrito el archivo ni su borrador.** Para persistir un cambio importante, usa ⌘S y comprueba que termine.
- Una escritura externa directa puede dejar visible el texto anterior hasta resolver el conflicto nativo al guardar.
- Párrafos y bloques de código individuales enormes aún pueden causar pausas. Hace falta ampliar la cobertura de edición sostenida y memoria/Leaks.
- Al cambiar de firma pueden desaparecer las entradas de Recientes. Abrir los archivos de nuevo repuebla la lista.
- La validación con VoiceOver hablado sigue pendiente.

Resultados, fechas y límites: [Validación](docs/VALIDATION.md). Próximas etapas: [guía del proyecto](PROJECT_GUIDE.md).

## Pruebas

```bash
./script/test_all.sh
```

Ejecuta doce suites y conserva resultados por suite. Para añadir la comprobación de metadatos del bundle:

```bash
./script/test_all.sh /ruta/a/MarkD.app
```

Los benchmarks y recorridos UI se ejecutan por separado. La [regresión de apertura y guardado](Tests/DocumentOpeningRegression.md) describe los recorridos asistidos de guardado y recuperación y no forma parte del total automático.

## Empaquetado local

Para este paso necesitas `uv` disponible. Prepara las herramientas aisladas desde la raíz:

```bash
uv venv .build/dmg-tools
uv pip install --python .build/dmg-tools/bin/python --require-hashes -r script/dmg/requirements.txt
./script/package_dmg.sh
```

Genera `dist/MarkD-1.0.2-Installer.dmg`, con MarkD a la izquierda y Aplicaciones a la derecha. Valida la app y la imagen, y rechaza sobrescribir un archivo existente. Admite otra ruta de salida libre como primer argumento.

Las herramientas del instalador tienen versiones y hashes fijados y se usan durante el desarrollo. Este comando genera la imagen para pruebas locales. El instalador estable firmado y notarizado se distribuye como adjunto de GitHub Releases.

## Colaborar

Antes de cambiar el proyecto, lee [PROJECT_GUIDE.md](PROJECT_GUIDE.md) y las [instrucciones para agentes](AGENTS.md).

Al reportar un error, incluye la versión de MarkD y macOS, los pasos para reproducirlo y el resultado esperado. Usa un ejemplo mínimo sin documentos privados ni credenciales. Si aparece un error de guardado, conserva el texto mediante Guardar como en una copia separada antes de cerrar.

## Licencia y autor

Licencia [MIT](LICENSE). Autor **Andrés Vargas**. [Perfil en GitHub](https://github.com/JAndresVC)

Sparkle conserva sus [avisos de licencia](MarkD/Sparkle-LICENSE.txt).
