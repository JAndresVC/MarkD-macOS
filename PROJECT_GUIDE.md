# MarkD: guía del proyecto

MarkD 1.1 (build 36) es la versión estable. [Instalador notarizado](https://github.com/JAndresVC/MarkD-macOS/releases/tag/v1.1.0-dmg) · [Código de la build 36](https://github.com/JAndresVC/MarkD-macOS/tree/v1.1.0) · [Resultados de validación](docs/VALIDATION.md).

## MarkD 1.1 estable (build 36)

El código procede de la copia usada para compilar y empaquetar el DMG. La edición estable conserva el identificador, el requisito de firma, los permisos y la configuración de Sparkle de la 1.0.2. Apple aceptó la notarización, Gatekeeper verificó el DMG y la app, y Andrés confirmó la apertura en la segunda Mac.

La etiqueta `v1.1.0-dmg` identifica el instalador que usa el catálogo HTTPS de Sparkle. La etiqueta `v1.1.0` identifica sus fuentes. Se probó el salto público de 1.0.2 (29) a 1.1 (36) en una copia de prueba. La app relanzada coincidió con la del instalador público. [Catálogo estable](https://jandresvc.github.io/MarkD-macOS/stable/appcast.xml).

## MarkD 1.1 RC1 local (build 35)

La RC1 se preparó como una beta local separada de la 1.0.2. El paquete se llama **MarkD Beta.app**, lleva identificador propio y no consulta el catálogo estable. Mantener la app pública en Aplicaciones intacta. No ejecutar los recorridos AppleScript históricos por nombre de proceso cuando haya dos copias. El iniciador de desarrollo distingue la beta por el identificador.

- El parser añade tablas con alineación por columna y separadores escapados, imágenes en líneas independientes y marcadores de tareas. Buscar incluye las celdas y el texto alternativo. Las filas de tablas y listas se construyen bajo demanda.
- Las casillas de Vista previa modifican el carácter central del marcador a través del editor de esa ventana. Conservar selección, BOM, saltos de línea, borradores y la fuente exacta. Probar ⌘Z y ⇧⌘Z en la ventana real después de cada cambio.
- Las imágenes requieren una ruta relativa al documento guardado y acceso al archivo, a veces mediante el selector de macOS. No se solicitan URLs remotas ni se siguen enlaces simbólicos. Límites de decodificación de 20 MiB, 50 megapíxeles y miniatura de hasta 1280 píxeles. Mostrar el primer fotograma.
- La guía de bienvenida incluye ejemplos en los cuatro idiomas. Las casillas tienen etiqueta y estado, los encabezados de tabla son accesibles y la barra de macOS 27 solo actualiza su estado de tamaño cuando cruza los 780 puntos. Mantener el modo compacto y el fallback del selector.
- La beta inicial falló al abrir porque macOS rechazaba la combinación de firmas locales. Empaquetar con la variable MARKD_SIGNING_IDENTITY apuntando a una identidad Apple Development válida. El script comprueba el equipo de firma de la app y los componentes de Sparkle. Conservar Hardened Runtime, permisos y sandbox.

La candidata local conserva `MarkD Beta.app` y `com.Andres.MarkD.Preview`. Bienvenida muestra **1.1 RC1**. El instalador de prueba sustituye la beta en Aplicaciones y mantiene separado el contenedor de la edición estable. Usa firma Apple Development y catálogo desactivado. Los cambios de la Beta 5 a la RC1 se limitan al etiquetado, el empaquetado y la documentación.

En la Beta 5 instalada pasaron los tres recorridos previos a la candidata. MarkD recargó un guardado de TextEdit con Buscar activo y el historial anterior no modificó la tarea nueva. El guardado inmediato desde Recientes se comprobó dos veces, incluida una tras reiniciar, preservando BOM, CRLF y Unicode. Una copia aislada recuperó un archivo existente y un documento sin nombre después de cerrar el proceso tras persistir ambos borradores. Se guardaron como documentos independientes, conservando el original. Ver [pruebas de la candidata](docs/VALIDATION.md).

La RC1 build 35 se instaló en Aplicaciones con respaldo de la Beta 5. Pasaron la recarga desde TextEdit, dos guardados inmediatos desde Recientes tras reiniciar y la recuperación de dos borradores tras un cierre forzado en una copia aislada de la misma build. La 1.0.2 instalada conservó su identidad y su build 29. La preparación de la 1.1 estable se hace por separado y la verificación de la transición de Sparkle usa un contenedor aislado.

### Búsqueda y Vista previa desde la Beta 5

Desde la **Beta 5 (build 34)**, Buscar en Vista previa espera brevemente mientras el usuario escribe y cancela el análisis anterior. La búsqueda usa los bloques preparados y publica resultados asociados a la fuente exacta, la consulta y el idioma de búsqueda. Si cambian, la interfaz muestra el progreso y suspende la navegación hasta obtener resultados actuales.

Los comandos de navegación deben volver a revelar el resultado aunque siga seleccionado. La solicitud llega tanto al salto de bloque o fila como a la geometría exacta de texto. SwiftUI usa el identificador de línea de cada bloque directamente. Solo el bloque activo recibe el identificador y la solicitud de revelado. El segundo salto sigue reservado para filas de tablas y listas.

Cada ventana conserva un solo análisis de bloques y lo reutiliza al volver a Vista previa si los bytes siguen iguales. Cambiar de modo sigue desmontando los controles de Vista previa. Al marcar una tarea se actualizan las casillas y se conservan las coincidencias ya calculadas, pues el texto visible permanece igual.

Pasaron Release, las catorce suites incluidas las comprobaciones de metadatos, la firma local y la verificación del instalador. Ver [resultados de validación](docs/VALIDATION.md). Mantener la beta fuera del catálogo público. Queda ampliar la medición del desplazamiento inicial.

### Antecedentes de Beta 4 (build 33)

Buscar dejó de realizar un segundo salto a una fila inexistente al encontrar un párrafo. MarkdownSource pasó a distinguir siempre los bytes UTF-8, incluso en cadenas equivalentes en Unicode. La recarga descarta las acciones de casillas registradas para el contenido anterior y las tareas admiten tabuladores después del marcador de lista. La app extraída del DMG pasó las pruebas de dos ventanas, tablas, imagen local y búsqueda con 1.500 capítulos.

### Antecedentes de Beta 3 (build 32)
 Las dos primeras betas perdían el historial de Deshacer al marcar una tarea. La tercera difiere la edición al siguiente turno del hilo principal y reconoce el cambio de texto pendiente de esa ventana. Mantener la comprobación de recargas externas. Pasaron trece suites, metadatos y el recorrido de una ventana con el DMG. Conservar la [prueba de tareas](Tests/PreviewTaskRegression.md) para próximas entregas. Ver [resultados y límites](docs/VALIDATION.md).

## MarkD 1.0.2 (build 29)

La búsqueda emite coincidencias por bloque y por índice de segmento ascendente. Mantener ese orden al filtrar o agrupar. `previewRowMatches` localiza con búsqueda binaria la primera coincidencia de una fila y conserva los identificadores originales. La lista genera los marcadores en cada fila visible. El benchmark y los límites de la medición están en [VALIDATION](docs/VALIDATION.md). El 14 de diciembre pasaron Release, las doce suites y metadatos, firma, notarización, ticket, Gatekeeper, diseño y verificación de Sparkle. Se verificó la actualización pública 28 → 29 desde la app, incluidos documento, Recientes y ajustes.

## MarkD 1.0.1 (build 28)

Release configura el catálogo HTTPS estable de GitHub Pages y la clave pública de Sparkle. La build 25 se actualiza una vez mediante el instalador DMG. Desde 1.0.1, **MarkD → Buscar actualizaciones…** consulta el catálogo estable. El ensayo local del 12 de diciembre de 2026 actualizó la build 26 a la 27 por HTTPS con una clave de prueba. Tras el reinicio se conservaron el documento, Recientes, Español y Sepia.

## Objetivo y alcance

Lector y editor Markdown nativo para macOS, con lectura cómoda, edición predecible, navegación por teclado y varias ventanas. La distribución estable de la 1.0 usa un DMG firmado con Developer ID y notarizado por Apple.

## Arquitectura

- Proyecto `MarkD.xcodeproj` y esquema MarkD. El mínimo declarado es macOS 26.4. La 1.0 se verificó en macOS 27.3 con Xcode 27.2 sobre Apple Silicon. La ejecución en 26.4 sigue pendiente.
- El editor y la Vista previa usan SwiftUI y AppKit. El actualizador usa Sparkle 2.10.1, fijado en Swift Package Manager. Las herramientas aisladas de empaquetado se usan durante el desarrollo.
- `MarkDAppDelegate.applicationDidFinishLaunching` configura `NSDocumentController.shared.autosavingDelay = 1`. SwiftUI debe crear antes su controlador; consultar el singleton desde `App.init` hizo fallar el arranque de una sonda experimental. Conservar este punto del ciclo de vida. Es una espera mínima, sin garantía de escritura inmediata.
- `FileDocument` y `DocumentGroup` gestionan lectura, guardado, autosave, conflictos y ventanas. La migración a otra API de documentos permanece aplazada.
- La escritura de borradores recuperables cubre archivos existentes y documentos sin nombre. El borrador se retira al confirmar que el archivo guardado contiene los mismos bytes. La recuperación abre una copia para preservar el original.
- ⌘S y Archivo → Guardar encolan la actividad de guardado de `NSDocument` sin espera síncrona. La regresión principal abre un archivo desde Recientes de Bienvenida y guarda inmediatamente, también tras reiniciar.
- Sparkle verifica el catálogo y el paquete antes de instalar. El catálogo y la clave pública se configuran mediante `MARKD_UPDATE_FEED_URL` y `MARKD_UPDATE_PUBLIC_KEY`. La build 25 estable tiene ambos valores vacíos y se instala manualmente desde el DMG. Las claves privadas deben permanecer fuera de Git.
- UTF-8 estricto, conservando BOM, Unicode y saltos de línea. Bytes inválidos producen error; no hay reparación ni conversión automática de otras codificaciones.
- Parser/esquema ignoran solamente el BOM inicial en su copia de análisis. El editor y los bytes guardados lo conservan.
- Un `NSTextView` permanece vivo entre Editar, Vista previa y RAW. Conservar selección, foco, posición y Undo. RAW permite seleccionar, copiar y buscar, sin edición.
- `NavigationSplitView` muestra esquema de encabezados y contenido. Navegación del editor por offsets UTF-16, incluidos LF/CRLF/CR y Unicode compuesto.
- Vista previa usa `LazyVStack` y prepara parser/esquema fuera del hilo de UI. Las tareas canceladas no publican snapshots antiguos; el parser comprueba cancelación entre líneas.
- Desde Beta 10, las filas de listas también se construyen bajo demanda. Buscar materializa primero el bloque y después la fila distante mediante una petición protegida por la fuente, consulta y resultado actuales. Conservar las dos etapas para encontrar filas aún no construidas.
- `MarkdownSource` distingue bytes UTF-8 exactos. Cachés acotadas por instancia; cambiar resultado activo, foco o tema no debe repetir el parser.
- Buscar en Vista previa usa la geometría de `Text.LayoutKey` para revelar la coincidencia precisa. Conservar selección, enlaces y accesibilidad; no sustituirla por centrado del bloque.
- La búsqueda Unicode cubre el carácter visible completo y evita duplicados dentro de caracteres compuestos.
- Una solicitud de navegación durante carga espera a los bloques. La navegación del esquema consulta Reducir movimiento; el recorrido al encabezado final con la preferencia activa pasó en Beta 10.
- Buscar en Editar/RAW se dirige al editor de la ventana activa incluso sin foco inicial y no actúa sobre documentos con una hoja modal.
- Temas y apariencia de ventana se propagan a todas las escenas. Desde Beta 11, Editar/RAW conservan el fondo nativo de selección y texto semántico legible con y sin foco. La selección de Vista previa mantiene los colores del tema. No aplicar la configuración de toolbar de documentos a Ajustes.
- Selector de modos: pestañas nativas en macOS 27 con compilador compatible; alternativa segmentada anterior. Conservar las guardas de compilador/disponibilidad.
- Por debajo de 780 puntos, usar el menú compacto rotulado. La ventana de documento tiene mínimo de 560 × 360 puntos; conservar la restricción de tamaño y comprobarla antes de modificarla.
- Bienvenida: nuevo documento, abrir, guía localizada y recientes nativos. Desde Beta 12, el botón Abrir invoca `NSDocumentController.shared.openDocument(nil)`, igual que Archivo > Abrir. AppKit conserva el acceso necesario durante la vida del documento. Cancelar mantiene la bienvenida; abrir un documento la oculta. No duplicar documentos ya abiertos.

## Archivos principales

| Archivo | Responsabilidad |
| --- | --- |
| `MarkD/MarkDApp.swift` | Escenas, comandos y Ajustes |
| `MarkD/ContentView.swift` | Modos, split view y toolbar |
| `MarkD/EditorView.swift` | Editor nativo, foco, Buscar, Undo y estilos |
| `MarkD/MarkDocument.swift` | Lectura/escritura UTF-8 y tipos de documento |
| `MarkD/RecoveryDraft.swift`, `RecoveryStore.swift`, `RecoveryView.swift` | Persistencia y recuperación de borradores |
| `MarkD/UpdateCommands.swift` | Comando manual de actualizaciones y configuración de Sparkle |
| `MarkD/MarkdownParser.swift` | Bloques, encabezados y parsing inline |
| `MarkD/MarkdownPreviewView.swift` | Vista previa, carga y navegación |
| `MarkD/DerivedValueCache.swift` | Fuente exacta, worker cancelable y cachés |
| `MarkD/PreviewSearch.swift` | Coincidencias, navegación y resaltado |
| `MarkD/PreviewSearchText.swift` | Geometría y desplazamiento nativos |
| `MarkD/SidebarView.swift` | Esquema de encabezados |
| `MarkD/AppTheme.swift` | Paletas y colores semánticos |
| `MarkD/ThemePresentation.swift` | Tema y apariencia de ventana |
| `MarkD/Localization.swift` | Textos y guía en cuatro idiomas |
| `MarkD/WelcomeView.swift` | Bienvenida y acciones de documentos |
| `MarkD/AppIdentity.swift` | Nombre y versión visible |
| `script/` | Compilación, pruebas y empaquetado |
| `script/dmg/` | Layout, fondo reproducible y requisitos del instalador |
| `script/test_dmg_layout.py` | Integración sobre el DMG montado |
| `Tests/` | Regresiones funcionales y sondas UI |

## Compilar y probar

Abre `MarkD.xcodeproj` y usa el esquema MarkD para compilar la edición estable. Desde la raíz puedes ejecutar `./script/test_all.sh`. Los iniciadores `Abrir MarkD.command` y `script/build_and_run.sh` corresponden al flujo piloto y buscan su identificador.

El runner ejecuta trece suites, conserva logs y códigos reales, continúa después de fallos y termina con salida no cero si alguna suite falla. La ruta opcional a un bundle añade metadatos. Benchmarks y pruebas UI se ejecutan por separado.

```bash
./script/benchmark_large_document.sh
./script/benchmark_preview_search.sh
./script/test_bundle_metadata.sh /ruta/a/MarkD.app
```

Los scripts seleccionan Xcode en Aplicaciones y admiten `DEVELOPER_DIR`. Las pruebas UI necesitan permisos de Accesibilidad y una app de QA aislada; no usar documentos privados ni terminar procesos de uso personal. La [regresión de apertura y guardado](Tests/DocumentOpeningRegression.md) requiere comprobar bytes, alertas y estado Edited; escribir bytes en disco no basta para aprobar un guardado que muestra error.

## Paquetes locales

Con `uv` disponible, preparar las herramientas desde la raíz:

```bash
uv venv .build/dmg-tools
uv pip install --python .build/dmg-tools/bin/python --require-hashes -r script/dmg/requirements.txt
./script/package_dmg.sh
```

El resultado es `dist/MarkD-1.1-Installer.dmg`. El script compila Release, exige SDK 27 o posterior, verifica los metadatos, el icono, la firma y la integridad. Acepta otra ruta de salida libre y rechaza sobrescribir un DMG. Los requisitos de desarrollo del instalador tienen versiones y hashes fijados en `script/dmg/requirements.txt`.

El layout nativo del instalador muestra MarkD y Aplicaciones sobre fondo claro. Su configuración y fondo viven en `script/dmg/`; no cambia preferencias globales de Finder. Después de montar la imagen en solo lectura, comprobarla con:

```bash
.build/dmg-tools/bin/python script/test_dmg_layout.py '/Volumes/Instalar MarkD'
```

`MARKD_APP_PATH` permite reempaquetar un bundle ya validado sin recompilar; conserva los controles y exige una ruta de salida libre. Comparar la app montada con el original y desmontar al terminar. El test de layout no instala ni ejecuta MarkD.

Cada entrega que modifique la app o corrija errores debe incrementar beta/build y entregar un DMG local validado, conservando los anteriores. Una edición documental o exportación del mismo código no requiere otra beta. Este flujo no autoriza instalación automática, cambios adicionales de firma/entitlements ni publicación de instaladores.

## Límites abiertos

- **Pérdida de ediciones aún sin persistir.** La recuperación llega hasta el último borrador escrito. Para un cambio importante, guarda con ⌘S y comprueba que termine.
- Escrituras externas directas pueden mantener la vista antigua hasta resolver el conflicto nativo. Las pruebas de escritura coordinada no prueban sincronización en vivo con todos los editores.
- Beta 14 comprobó el contraste del selector compacto en los seis temas a 560 × 360 puntos de contenido en copia aislada y su funcionamiento a 560 puntos de ancho en la app instalada. La altura mínima en la instalación y el cruce de la corrección con los cuatro idiomas siguen pendientes.
- Se reprodujo la desaparición de las entradas de Recientes al actualizar entre dos compilaciones con firma local. Los archivos permanecieron intactos. Queda aislar el papel de la firma.
- Párrafos/código individuales enormes, edición sostenida y memoria/Leaks necesitan más cobertura. Las filas de listas grandes tienen la corrección bajo demanda de Beta 10.
- Los recorridos de apertura y guardado controlados pasaron en la 1.0. Queda ampliar la cobertura a más documentos y volúmenes.
- VoiceOver hablado y la ejecución en macOS 26.4 permanecen aplazados. Hay una prueba histórica de navegación al encabezado final con Reducir movimiento activo.
- Tablas, imágenes locales y tareas están disponibles en la 1.1. Notas al pie, filtrado del esquema y tema automático siguen como propuestas.
- Las versiones para iPhone y iPad quedan fuera del alcance de esta entrega.

## Roadmap por criterios

| Etapa | Criterio |
| --- | --- |
| Beta 9 entregada | Bloques bajo demanda y análisis asíncrono; regresiones y QA sintética |
| Beta 10 entregada | Filas de listas bajo demanda, búsqueda distante y recorridos seleccionados de interfaz/accesibilidad |
| Beta 11 entregada | Contraste de selección con y sin foco en Editar/RAW |
| Beta 12 entregada | Apertura nativa desde bienvenida, guardados/Undo, Recientes/reinicio y versiones exactas en el caso controlado |
| Beta 13 entregada | Autoguardado periódico de un segundo, comparación y recuperación, Undo/Redo, varias ventanas, archivo grande y DMG local |
| Beta 14 entregada | Contraste del selector compacto, seis temas, comprobación instalada y DMG local |
| Beta 18 y 19 piloto | Descarga, primera apertura y actualización desde la app en otra Mac |
| Beta 20 | Borradores recuperables de archivos existentes y documentos sin nombre |
| RC3 y 1.0 local | Guardado inmediato desde Recientes de Bienvenida, también tras reiniciar |
| Instalador público 1.0 | DMG notarizado publicado. Gatekeeper lo aceptó y se comprobó apertura, guardado y reapertura en una segunda Mac |
| 1.0.1 · 13 dic 2026 | Catálogo estable firmado y consulta desde la build 28 instalada. El 14 de diciembre se alineó main con la etiqueta y se actualizó la descripción del repositorio. |
| 1.0.2 | Búsqueda en listas largas optimizada y actualización pública desde 28 verificada |
| 1.1 | DMG notarizado público, fuentes etiquetadas y actualización por Sparkle desde la 1.0.2 verificada. |

Antes de ofrecer una actualización del piloto a la edición estable, comprobar la transición entre firmas, incluidos documentos y Recientes.

## Reglas de colaboración y relevo

1. Leer esta guía y `git status --short` antes de actuar; conservar cambios previos y no descartar trabajo ajeno.
2. Revisiones/diagnósticos permanecen en solo lectura salvo autorización para editar.
3. Comprender los callers y reproducir el fallo antes de corregirlo; reutilizar componentes existentes/nativos.
4. Mantener validación, seguridad de datos, accesibilidad y manejo de errores. No añadir dependencias o migraciones especulativas.
5. Conservar editor, Undo, fuente exacta y manejo nativo de documentos.
6. Tras cambios materiales, actualizar esta guía y ejecutar regresiones relevantes. Compilar no demuestra por sí solo que un bug esté resuelto.
7. Antes de cambiar icono/diseño aprobado, presentar una variante para revisión.
8. Conservar betas anteriores y verificar el paquete si cambia la app.
9. No incluir documentos personales, credenciales, compilaciones ni configuraciones locales en Git. No omitir controles de secretos ni publicar resultados incompletos como seguros.
10. Publicar/instalar y cambiar firma o historial requieren un encargo específico; una tarea de revisión no los autoriza.

Al detener una tarea, registrar objetivo, cambios, pruebas con códigos reales, límites y siguiente paso. Si el alcance es de solo lectura, entregar el relevo fuera de los archivos del proyecto. Conservar la distinción entre hechos comprobados, hipótesis y propuestas.

## Identidad y licencia

La estable conserva `com.Andres.MarkD`. La candidata local usó `com.Andres.MarkD.Preview` para aislar preferencias y documentos recientes. Autor: Andrés Vargas. Código bajo [MIT](LICENSE).

## Preparación de publicación (2026-11-12)

La preparación conservó el historial público separado, MIT, el crédito Andrés Vargas y correo privado de GitHub, sin incorporar el historial del repositorio de trabajo. El remoto se configuró únicamente después de aprobar la publicación. Esta preparación reunió el código de Beta 12 con documentación apta para publicar; no añade funciones a la app ni requiere Beta 13 por los cambios documentales.

Los controles locales de archivos e historial con Gitleaks y TruffleHog terminaron con salida 0 y sin hallazgos. Semgrep terminó con salida 0, sin hallazgos/errores, sobre 77 archivos; su cobertura de Swift/Bash es genérica. Release/Analyze, once suites, metadatos, firma local y empaquetado de comprobación de esta copia también pasaron. El identificador del estado local revisado se consulta con `git rev-parse HEAD`; el historial usa únicamente la identidad noreply aprobada. Resultados en [docs/VALIDATION.md](docs/VALIDATION.md), separados de la QA funcional del 2026-11-10.

Antes de publicar, verificar el estado final con Gitleaks, TruffleHog y las reglas locales de Semgrep, incluidos los commits nuevos; conservar los hooks existentes. La cobertura genérica de Semgrep no sustituye una revisión específica de Swift.

## Publicación del código

El código Beta 12 se publicó en [JAndresVC/MarkD-macOS](https://github.com/JAndresVC/MarkD-macOS), rama `main`, con licencia MIT. El primer envío fue el commit `fa13d9a`, revisado antes de publicar. El remoto `origin` de esta copia apunta a ese repositorio. La actualización de Beta 13 incorpora autoguardado periódico y su documentación de validación. La historia pública sigue siendo independiente y conserva MIT y los créditos aprobados.

La etiqueta pública `v1.0.0` apunta al commit de la build 25 validada. El DMG estable está firmado con Developer ID Application, lleva adjunto el ticket de Apple y está publicado para instalación manual. Las versiones piloto quedan como antecedentes. [Release estable de MarkD 1.0](https://github.com/JAndresVC/MarkD-macOS/releases/tag/v1.0.0)
