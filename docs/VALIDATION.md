# Validación de MarkD

## MarkD 1.0.2 (build 29) · 2026-12-14

La compilación Release arm64, las doce suites y los metadatos terminaron con código 0. La prueba de filas cubre la primera y la última, filas distantes, huecos y varias coincidencias por fila. Las suites de desplazamiento y documentos comprueban la búsqueda y las listas en vistas nativas.

En una lista sintética con 50.000 coincidencias, la mediana de cinco recorridos de 1.000 consultas de fila pasó de 29,60 ms con el filtro a 0,20 ms con búsqueda binaria. Otra ejecución de `script/benchmark_preview_search.sh` dio 0,41 ms. La medición aísla la localización por fila y excluye el análisis del libro, el diseño y el dibujo de la ventana.

La app conserva el identificador, el catálogo, la clave pública y los permisos de la build 28. Apple aceptó el instalador sin incidencias. Se validaron el ticket adjunto, la firma de la app y del DMG, Gatekeeper en ambos, el contenido montado contra el original y el diseño del instalador. La descarga pública del [DMG de 1.0.2](https://github.com/JAndresVC/MarkD-macOS/releases/tag/v1.0.2) coincidió byte por byte con el original de 4.210.255 bytes. La [web](https://jandresvc.github.io/MarkD-macOS/) y el [catálogo estable](https://jandresvc.github.io/MarkD-macOS/stable/appcast.xml) apuntan al mismo archivo. Se comprobaron ambas firmas de Sparkle con la clave pública estable. El catálogo piloto conservó su contenido.

### Actualización desde 1.0.1 a 1.0.2

En una Mac con Apple Silicon y macOS 27.3 se guardó un documento sintético con ⌘S en la build 28 y se verificó su presencia en Recientes. **MarkD → Buscar actualizaciones…** ofreció la versión 1.0.2. Sparkle descargó la actualización pública y, al elegir instalar y reiniciar, Bienvenida mostró 1.0.2.

La aplicación instalada coincidió con la copia del DMG y pasó la verificación de firma y Gatekeeper. Se conservaron el idioma y el tema. Al abrir el archivo desde Recientes, los 274 bytes originales coincidieron con la copia guardada en la 28. Tras editar y guardar en la 29, se reabrió desde Recientes y se cotejaron los 328 bytes esperados. Otra consulta indicó que la 1.0.2 era la más reciente. Esta prueba cubre una Mac y la reapertura manual del documento.

## MarkD 1.0.1 (build 28) · 2026-12-13 y 14

Pasaron doce suites y metadatos. El DMG firmado con Developer ID y notarizado pasó validación del ticket y Gatekeeper. El catálogo público y el instalador descargado coincidieron con los archivos verificados y pasaron la comprobación de firmas de Sparkle. La app instalada guardó el documento sintético y recuperó el cambio desde Recientes tras reiniciar. Buscar actualizaciones indicó que la 1.0.1 era la versión más reciente.

El ensayo 26 → 27 fue local, con otro catálogo y otra clave. Esa comprobación de la 28 solo cubrió la consulta. La instalación se verificó al publicar la 29. La comprobación de la etiqueta antes de alinear la rama principal el 14 de diciembre terminó con código 0 en Gitleaks, TruffleHog y Semgrep. Semgrep analizó 87 archivos y omitió una imagen grande. La cobertura de Swift y shell es genérica.

## Distribución pública de MarkD 1.0 (build 25) · 2026-12-07

El DMG estable se firmó con Developer ID Application. Apple aceptó la notarización sin advertencias y la validación del ticket adjunto y de Gatekeeper pasó. El archivo descargado desde GitHub coincidió byte por byte con el DMG local verificado. [Publicación y SHA-256](https://github.com/JAndresVC/MarkD-macOS/releases/tag/v1.0.0)

En una segunda Mac, Andrés confirmó que la app abrió, guardó con ⌘S y conservó la edición al reabrir desde Recientes. La versión de macOS de ese equipo no quedó registrada. El canal estable de Sparkle, la ejecución en macOS 26.4 y VoiceOver hablado siguen pendientes.

## MarkD 1.0 (build 25) · 2026-12-05

Esta copia de código compiló en Release para arm64 con Xcode 27.2 en macOS 27.3 y la versión de Sparkle fijada en `Package.resolved`. Las doce suites de `script/test_all.sh` y la comprobación de metadatos del bundle terminaron con salida 0. La prueba de interfaz corresponde a la instalación local descrita a continuación.

En la 1.0 instalada en macOS 27.3, abrir un documento sintético desde Recientes de Bienvenida, editar y pulsar ⌘S funcionó seis veces, tres después de reiniciar el proceso. El documento conservó BOM UTF-8, CRLF y Unicode. La reapertura final desde Recientes mostró las seis ediciones y confirmó los bytes esperados en la ruta original. El [procedimiento de regresión](../Tests/DocumentOpeningRegression.md) describe el recorrido.

En pruebas de recuperación con la Beta 20, se recuperaron borradores de un archivo existente y de un documento sin nombre tras un cierre forzado. La recuperación abrió una copia y preservó el original. Una edición que aún no se ha escrito en el borrador ni en el archivo puede perderse.

La prueba del piloto en otra Mac comprobó la primera apertura de Beta 18 y la actualización desde el menú a Beta 19. La build 25 se compiló con el catálogo y la clave pública de Sparkle sin configurar.

## Beta 14 · 2026-11-25

La entrega local se comprobó en macOS 27.3, Xcode 27.2 y SDK macOS 27.2. Pasaron las once suites, el build Release, los metadatos y el instalador local. Se verificaron la firma, la integridad, el diseño y la coincidencia del contenido del DMG con Release.

En QA aislada a 560 × 360 puntos de contenido, el contraste estimado del rótulo del selector pasó de 2,71–3,92:1 a 7,50–14,17:1 en los seis temas. En la app instalada, el selector y Buscar funcionaron en los tres modos a 560 puntos de ancho con la barra lateral visible. También se comprobó la búsqueda en un libro sintético de 5,42 MB y el guardado exacto de un documento pequeño tras Deshacer.

En una prueba controlada, reiniciar Beta 13 y reemplazarla por el mismo binario conservaron una entrada de Recientes. Al actualizar a Beta 14 con el mismo identificador de aplicación y firma ad hoc, la entrada desapareció de Bienvenida y del menú Archivo. Volver al binario anterior tampoco la recuperó. El archivo se conservó intacto. La causa específica sigue en estudio.

## Beta 13 · antecedentes

Versión 0.2.0, build 13. QA funcional del 2026-11-14 en macOS 27.2.1 (26B131), Xcode 27.2 (27B52), SDK 27.2, arm64.

## Beta 13 y actualización del código público (2026-11-14)

Esta copia incorpora los mismos archivos de código, recursos, proyecto, scripts y pruebas de la entrega local Beta 13. El procedimiento manual adapta sus enlaces a este resumen público. La documentación pública conserva su alcance y fechas. Las pruebas funcionales y del instalador descritas aquí proceden de la entrega local; la transferencia del mismo código no representa un nuevo recorrido UI ni otra beta.

El control conservó `autosavingDelay = 0` y SwiftUI realizó sus autoguardados habituales. La variante corta configuró un segundo después de crear el controlador SwiftUI. Un observador iniciado antes de pegar comprobó bytes cada 20 ms. Tiempos desde iniciar el pegado hasta observar los bytes exactos, con tres muestras por variante.

| Variante | Muestras, segundos | Mediana |
| --- | --- | --- |
| Control | 15,136 / 15,035 / 15,037 | 15,037 s |
| Un segundo | 1,118 / 1,049 / 1,058 | 1,058 s |

Con cierre SIGKILL programado a los 8,071 s, el control perdió la última línea; la variante corta recuperó el contenido exacto. La primera sonda consultaba el controlador desde `App.init` y falló al arrancar antes de la preparación de SwiftUI. Se retiró esa consulta temprana. La app de entrega configura el intervalo desde `applicationDidFinishLaunching`.

El Release final pasó arranque, restauración, Undo/Redo y cambios de modo. Una edición Unicode llegó al disco en 1,136 s. Otro cierre a los 8,058 s conservó un archivo existente y el autosave de un documento nuevo sin ruta; ambas ventanas se restauraron y el primer guardado del nuevo fue exacto. Los cierres se limitaron a una copia QA con identidad independiente y ejecutable idéntico al Release al comparar copias sin firma.

Libro sintético de 4.830.318 bytes: edición/autoguardado en 4,266 s, Vista previa, búsqueda al capítulo 1399 y Undo/guardar exactos. No es un perfil de edición sostenida, memoria o energía. El tiempo superior al intervalo configurado confirma que no hay un plazo garantizado de escritura.

Once suites, cero fallos; Release/Analyze, metadatos y firma local aprobados. El DMG local pasó integridad, layout/fondo, solo lectura y comparación exacta del payload con Release; desmontado. Son comprobaciones de una entrega local; el repositorio publica código fuente.

La ejecución en macOS 26.4 queda aplazada por falta de un entorno de prueba. Se mantiene el mínimo técnico declarado y se documenta esa cobertura sin validar. La estabilización local se evalúa en macOS 27.2.1. VoiceOver hablado, matriz visual restante, validación de Beta 13 instalada y uso diario continúan pendientes. El riesgo residual de perder cambios antes de persistir no se considera aceptado ni resuelto.

## Controles de la copia pública actualizada (2026-11-14)

Los archivos técnicos coinciden byte por byte con la entrega validada de Beta 13. El árbol conserva 90 archivos y no incorpora informes privados, rutas personales, compilaciones, instaladores ni historia del repositorio privado. No se repitieron build o suites para transferir el mismo código.

Gitleaks archivos/historial y TruffleHog filesystem/historial terminaron 0, sin hallazgos. Verificación externa de credenciales desactivada. Semgrep local terminó 0, con 77 archivos, cero hallazgos/errores y cobertura genérica Swift/Bash; el icono preexistente de más de 1 MB se omitió por tamaño. Se conservan los hooks normales de commit/push para los commits de esta actualización.

## Antecedentes de Beta 12


Versión 0.2.0, build 12. La QA funcional de esta versión corresponde al 2026-11-10; la preparación de la copia pública comenzó el 2026-11-12.

## Verificaciones de esta copia (2026-11-12)

Release y Analyze de esta copia terminaron con salida 0 en macOS 27.2.1, Xcode 27.2 (27B52), destino arm64. Las once suites automáticas, los metadatos del bundle y la firma estricta local también pasaron. Estos resultados corresponden a la copia preparada el 2026-11-12; no incluyen un nuevo recorrido UI.

Las herramientas de empaquetado se prepararon en un entorno aislado con `uv --offline` y `--require-hashes`: Python 3.14, `dmgbuild` 1.6.7, `ds-store` 1.3.3 y `mac-alias` 2.2.3. No se incorporan a la app. La imagen de comprobación, creada fuera del árbol público, pasó empaquetado e integridad, montaje de solo lectura, layout, metadatos, firma y comparación exacta con el Release de esta copia. Se desmontó al terminar. Es evidencia local de la preparación; no se incluye como descarga pública ni sustituye el DMG de la entrega de Beta 12.

Gitleaks sobre archivos e historial completo y TruffleHog sobre filesystem e historial terminaron con salida 0, sin hallazgos. La verificación externa de credenciales estuvo desactivada. Semgrep local terminó con salida 0, sin hallazgos ni errores: 77 archivos, incluidos los dos Python del instalador. Swift/Bash tienen cobertura genérica; no es análisis semántico específico de esos lenguajes. El icono PNG preexistente de 1024 px se omitió por tamaño (>1 MB); no cambió en esta preparación.

La revisión de privacidad no encontró rutas personales, informes privados ni metadatos locales de Xcode en los 90 archivos publicables. Código, recursos, configuración y pruebas coinciden con Beta 12; el procedimiento de regresión solo cambia su enlace al resumen público. Los hooks normales de Git se conservan y el estado local se verificó antes de la publicación inicial. Los resultados funcionales de las secciones siguientes mantienen sus fechas históricas.

La preparación se mantuvo local hasta aprobar el destino. El primer envío publicó el commit `fa13d9a` en [JAndresVC/MarkD-macOS](https://github.com/JAndresVC/MarkD-macOS), rama `main`, con 90 archivos. Se comprobó acceso público sin autenticación y coincidencia del commit remoto con el aprobado. La licencia MIT y el crédito Andrés Vargas se conservan. Esta actualización de estado no añade QA funcional ni distribuye instaladores.

## QA funcional de Beta 12 (2026-11-10)

Entorno: macOS 27.2.1 (26B131), Xcode 27.2 (27B52), SDK macOS 27.2 (26B118), arm64. El mínimo de ejecución declarado es 26.4; no se ejecutó allí.

`script/test_all.sh` pasó once suites con cero fallos. Los metadatos se ejecutaron después por separado, con salida 0. Parser: 15 casos; localización: 4; búsqueda: 8; scroll: 4; documentos de Vista previa: 4 grupos; seguridad del editor: 5; I/O: 6; navegación: 5; Buscar del editor: 5. Temas/apariencia/caché y encabezados accesibles también pasaron.

Release y Analyze terminaron con salida 0. Xcode avisó de destinos arm64/x86_64 coincidentes y seleccionó arm64. La firma local estricta pasó. Esta evidencia no representa una prueba en Intel ni en macOS 26.4.

### Apertura, guardado y versiones

En Beta 11 se reprodujo un fallo al abrir desde la bienvenida: Guardar escribió los bytes nuevos, pero mostró permiso denegado y mantuvo Edited. Abrir un archivo equivalente mediante Archivo > Abrir pasó en la misma carpeta. Guardar como rescató el contenido del caso fallido.

Beta 12 usa el flujo nativo de `NSDocumentController` para Abrir desde la bienvenida. En el Release corregido pasaron tres ciclos de edición/Guardar/Vista previa/RAW/Editar/Undo/Guardar, reapertura desde Recientes y reinicio de la app: diez guardados exactos, con estados de 179 y 204 bytes, sin alerta ni Edited residual. El archivo sintético conservó BOM, CRLF y Unicode. Cancelar Abrir volvió a la bienvenida.

La consulta de versiones nativas encontró cero en el caso fallido, tres en el control nativo y trece en Beta 12. Las versiones legibles de los controles coincidieron por hash con los estados esperados y no tenían conflictos. No se exige una versión por pulsación o guardado; macOS puede agruparlas.

El recorrido aisló y corrigió esta entrada de apertura. Faltan otros documentos y volúmenes; no demuestra que todo error de permisos tenga la misma causa. El [procedimiento de regresión](../Tests/DocumentOpeningRegression.md) es integración UI asistida y no forma parte del runner automático.

### Paquete local

La imagen `MarkD-0.2.0-Beta-12-Installer.dmg` pasó integridad, metadatos, firma local, montaje de solo lectura, layout/fondo y comparación del bundle montado con el Release probado. Se desmontó al terminar y se conservaron las imágenes anteriores.

El layout mantiene la presentación MarkD junto a Aplicaciones aprobada el 2026-11-09. La ronda de Beta 12 comprobó la configuración incrustada; no repitió la inspección visual de Finder de aquella fecha. Firma para pruebas, sin Developer ID ni notarización. No hubo instalación automática.

## Antecedentes de Beta 10 y Beta 11

Beta 10 (2026-10-13) añadió filas de listas bajo demanda. Pasaron búsqueda hasta el último resultado y vuelta en listas sintéticas de 2.000 filas, junto con la regresión de listas. La mediana de pausa UI de la sonda de 1.000 filas pasó de 1.172,54 ms a 40,29 ms, con tres muestras por variante; no mide apertura total de cualquier documento.

La navegación al encabezado final con Reducir movimiento activo pasó en Beta 10. Los controles/encabezados del árbol de accesibilidad tienen evidencia, pero la sesión hablada de VoiceOver sigue pendiente. Los ajustes temporales se restauraron tras la prueba; Beta 12 no volvió a activarlos.

Beta 11 (2026-10-30) comprobó el contraste de selección de Editar/RAW en seis temas, con y sin foco. La corrección usa fondo de selección nativo y texto semántico del sistema. Vista previa mantiene su selección del tema. Son resultados de aquella entrega, no una nueva matriz completa de esta copia.

## Rendimiento histórico de Beta 9 (2026-10-04)

Sonda optimizada en ventana nativa oculta de 800 × 600 puntos, una muestra por tamaño:

| Documento sintético | Layout inicial anterior | UI inicial después | Espera posterior hasta contenido |
| --- | --- | --- | --- |
| 275.890 bytes | 1.703 ms | 21 ms | 111 ms |
| 1.379.890 bytes | 8.699 ms | 26 ms | 447 ms |
| 4.140.390 bytes | 28.093 ms | 67 ms | 1.325 ms |

En la última muestra, aproximadamente 1,39 s hasta contenido disponible. Los 67 ms representan la interfaz de carga, no el documento listo. No son garantías del tiempo de apertura ni mediciones del renderizado de todos los bloques.

La entrega de Beta 9 pasó once suites más metadatos, Debug/Analyze y Release. Se verificaron análisis fuera del hilo principal, cancelación, invalidación por fuente UTF-8 exacta, navegación distante solicitada durante carga y reemplazo de un documento sin publicar resultados obsoletos. La regresión de navegación pendiente falló antes de corregirse (133) y pasó después (0).

El recorrido UI aislado usó un libro sintético de 2.759.890 bytes: Vista previa, desplazamiento, búsqueda entre capítulos lejanos, 36.000 coincidencias con navegación circular, edición, Undo y guardado con bytes exactos. Encabezados del árbol de accesibilidad y Buscar nativo en RAW pasaron; no equivalen a VoiceOver hablado.

El DMG local de Beta 9 también pasó integridad, firma, metadatos, montaje de solo lectura, comparación con Release y enlace a Aplicaciones. SHA-256 de aquella imagen: `d15b102898995fe4f4f7f68d8a95e0b6994a452a4d7bd8c0bc2e67906dc220a2`.

Las capturas del README proceden de Beta 9 y un documento sintético pequeño, preparadas el 2026-10-12. Se conservan con ese rótulo; no repiten la QA ni prueban la apariencia actual en toda la matriz.

## Límites registrados en Beta 12 antes de RC1

- Recuperación anterior al guardado/autosave: un cierre forzado a los 7,325 s de una edición restauró el original. La recuperación después de confirmar autosave sí pasó. No se cambió su programación nativa ni se garantiza recuperar cada pulsación.
- Sincronización visual inmediata de escrituras externas directas.
- Párrafos/código individuales enormes, edición sostenida y memoria/Leaks.
- VoiceOver hablado, altura mínima/matriz visual restante y actualización instalada preservando documentos y ajustes. La ejecución en macOS 26.4 está aplazada por falta de entorno.
- Seguimiento del guardado con otros documentos/volúmenes y uso diario. La corrección de Beta 12 cubre el caso controlado descrito arriba.

Los resultados no declaran RC1 ni 1.0 estable. Hace falta evaluar una mitigación o aceptar expresamente el límite anterior al autosave antes de aprobar la candidata.
