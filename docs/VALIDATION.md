# Validación de MarkD

## MarkD 1.1 estable (build 36) · lanzamiento

Se compiló en una copia separada del árbol de la RC1. El código de la app se conservó y se configuraron la identidad estable `com.Andres.MarkD`, la versión, la firma Developer ID y el catálogo HTTPS de Sparkle. Se conservó la clave pública de la 1.0.2. El instalador utiliza el nombre MarkD.app.

Apple aceptó la notarización sin incidencias. El ticket adjunto se validó y Gatekeeper aceptó tanto el DMG como la app montada como Notarized Developer ID. Se comprobó el diseño, los metadatos y la integridad del paquete. Se aprobaron las 14 suites. Semgrep revisó 91 archivos sin hallazgos y omitió un PNG mayor de 1 MB. Gitleaks y TruffleHog revisaron los 104 archivos de la copia de compilación sin hallazgos. TruffleHog mantuvo desactivada la verificación externa. La build estable 29 en Aplicaciones y el canal público se conservaron. El SHA-256 verificado del DMG con ticket es `8755ac53b5ae85733d55f8ad3ce2842c31b933476f41bf21c9dfd6969732c081`.

Sparkle actualizó copias aisladas de **1.0.2 (29) a 1.1 (36)**. Se usó un catálogo firmado en localhost, con una clave temporal y un contenedor propio. El catálogo y el ZIP se descargaron y Sparkle reemplazó la copia de QA y la relanzó con la build 36. Se comparó el paquete instalado con el candidato aislado y se verificó su firma. Se conservó el SHA-256 del documento, se abrió desde Recientes, se mantuvo el tema Sepia y un borrador sintético existente se recuperó con sus bytes exactos. Al terminar, se cerró el servidor de localhost y se retiró la clave temporal.

La prueba local cubre validación, instalación y conservación de datos mediante Sparkle. Andrés confirmó que instaló y abrió este DMG en la segunda Mac.

### Publicación del DMG y activación de Sparkle

El 19 de diciembre de 2026, GitHub publicó la entrega estable `v1.1.0-dmg`. El DMG descargado coincidió byte por byte con el original y pasó la validación del ticket adjunto. La etiqueta `v1.1.0-dmg` identifica la entrega del instalador. Las fuentes de la build 36 están en [`v1.1.0`](https://github.com/JAndresVC/MarkD-macOS/tree/v1.1.0). [Entrega estable](https://github.com/JAndresVC/MarkD-macOS/releases/tag/v1.1.0-dmg).

Se desplegó el catálogo firmado en `b5f6bb2`. El archivo servido coincide con el preparado y ofrece primero la build 36 para Apple Silicon y macOS 26.4 o posterior. Se conservaron la entrada 29 y el catálogo piloto. La firma del catálogo y la del DMG descargado se verificaron con la clave pública de las builds 29 y 36. [Catálogo estable](https://jandresvc.github.io/MarkD-macOS/stable/appcast.xml).

En una copia de prueba de la 1.0.2 (build 29), Sparkle leyó el catálogo HTTPS público, ofreció la 1.1 y completó la actualización en la ruta temporal. La build 36 relanzada pasó la verificación de firma y todos sus archivos coincidieron con los del DMG publicado. La copia en Aplicaciones ya estaba en la build 36 antes de este ensayo.

## MarkD 1.1 RC1 local (build 35) · 2026-12-14

### Condiciones verificadas antes de empaquetar

- **Recarga desde TextEdit.** En la Beta 5 instalada se marcó y guardó una tarea en un documento sintético. Con Buscar activo, TextEdit guardó una tarea nueva en la misma posición y cambió el encabezado. La ventana abierta de MarkD actualizó su esquema, Vista previa y contador de búsqueda. ⌘Z no modificó la nueva tarea. Tras ⌘S, el archivo coincidió byte por byte con la edición de TextEdit.
- **Guardar desde Recientes.** Tras salir normalmente y verificar un nuevo PID, se abrió desde Bienvenida un Markdown con BOM, CRLF y Unicode. Se escribió una letra y se pulsó ⌘S en la misma secuencia. Al reabrir seguía presente; el segundo ciclo también guardó sin alerta ni estado Edited persistente. El archivo final coincidió con los bytes esperados.
- **Recuperación.** Una copia firmada de la Beta 5 con ID y contenedor de QA conservó los bytes del ejecutable al excluir la firma, Hardened Runtime y entitlements. Se observó la persistencia exacta de un borrador sin nombre y de otro de archivo existente. Solo entonces se forzó la salida del PID aislado, con el archivo original todavía intacto. Después de arrancar, Recuperación ofreció ambos. Se abrieron mediante Abrir copia, se guardaron con rutas nuevas y los archivos coincidieron byte por byte con las ediciones esperadas. Se comprobó que se retiraron ambos borradores tras guardar y que el original se conservó. Una edición aún sin persistir puede perderse.

### Verificación de la RC1 empaquetada

Se abrió la app extraída del DMG. Bienvenida mostró **1.1 RC1** y conservó Recientes de la Beta 5. Se reabrió el mismo fixture, se añadió un carácter con ⌘S inmediato y se comprobaron los bytes guardados, sin alertas.

Pasaron la compilación Release y las 14 suites. El DMG pasó integridad, disposición de Finder, metadatos y comprobación de firma. El paquete conserva los entitlements y el requisito de firma de la Beta 5. Semgrep completó 91 archivos sin hallazgos y omitió un PNG de más de 1 MB. SHA-256 del DMG `7f4e94211e893043d86a6d755d1759780331281a79d0282d2f31d79b87dcd7b3`.

La RC1 está destinada a pruebas locales con la firma Apple Development. Se reemplazó únicamente MarkD Beta.app en Aplicaciones y se guardó el respaldo firmado de la Beta 5. El contenido de la RC1 instalada coincidió con el del DMG. La recarga mediante TextEdit actualizó Buscar y preservó la tarea externa tras ⌘Z y ⌘S. Tras reiniciar el proceso, dos guardados inmediatos desde Recientes preservaron BOM, CRLF, Unicode y ambos cambios byte por byte. En una copia aislada de la misma build se repitió el cierre forzado y se recuperaron los dos borradores como archivos separados con bytes exactos. El original quedó intacto y ambos borradores se retiraron después de guardar.

## MarkD 1.1 Beta 5 (build 34) · 2026-12-14

Release para Apple Silicon con SDK 27.2 y pruebas en macOS 27.3. Pasaron las 14 suites, incluidas las de metadatos y las dos regresiones de revelado del mismo resultado en texto y código. La regresión vertical falló en la Beta 4. Semgrep completó el análisis local de 91 archivos sin hallazgos y omitió un PNG de más de 1 MB.

En la app extraída del DMG se abrió una copia de un libro real autorizado de 4.094.655 bytes. Pasaron Vista previa, los desplazamientos cerca del inicio, de la mitad y del final, el regreso desde Editar y RAW y la búsqueda sin resultados. Las búsquedas de control mostraron 5.121 y 104.429 coincidencias y pasaron el salto entre los extremos. Tras apartar de la pantalla la única coincidencia, ⌘G, la flecha anterior y la siguiente volvieron a mostrarla. SHA-256 confirmó que el original se conservó.

Cinco procesos por versión en orden alternado, con el mismo libro y una ventana de prueba de SwiftUI/AppKit. Cada fila muestra la mediana de las ejecuciones.

| Medición | Beta 4 | Beta 5 |
| --- | ---: | ---: |
| Primera Vista previa | 627 ms | 639 ms |
| Volver a Vista previa sin editar | 547 ms | 26 ms |
| Completar el cálculo de 104.429 coincidencias | 201 ms | 196 ms |
| Turno más largo observado durante esa búsqueda | 201 ms | 6,4 ms |
| Desplazamiento directo en inicio, mitad y final, p95 | 11,5 / 11,7 / 10,4 ms | 11,2 / 11,4 / 10,9 ms |

La medición del turno incluye la espera del bucle de eventos de la sonda. El tiempo de búsqueda corresponde al cálculo y agrupación de resultados y excluye la pausa breve de escritura. Las diferencias del desplazamiento fueron pequeñas en este documento. Quedan pruebas de desplazamiento con distintos tipos de bloques y de recarga coordinada desde otro editor.

El DMG local pasó la verificación de imagen, el diseño Finder, los metadatos y la firma Apple Development de la app. Se comparó la copia extraída con la compilación Release y se comprobó que el canal estable no está configurado. SHA-256 del instalador `dd7a1ce820ef940eedfac641159599e0b854e0287447dca312d6ce0f8856d65d`.

## MarkD 1.1 Beta 4 (build 33) · 2026-12-14

Pruebas locales en macOS 27.3 con Apple Silicon. Compilación Release, 13 suites y metadatos con salida 0. Se verificaron el DMG, la firma Apple Development, la disposición y la igualdad de la copia extraída con el contenido montado. Mantener esta beta local separada de la estable. No está notarizada para distribución pública.

### Documentos de prueba

- En la Beta 3 una tarea separada de la viñeta o el número por tabulación aparecía como texto. La prueba nueva falló antes de la corrección. En la Beta 4 se mostraron las tres casillas esperadas. Se probaron una edición previa, guardar, deshacer con Buscar activo, deshacer y rehacer la casilla y restaurar el original. Se modificó la segunda ventana, se comprobó que solo había cambiado su marcador, se volvió a ella desde el libro y se deshizo. Los dos archivos finales coincidieron byte por byte con sus originales, incluido el primero con BOM, CRLF y emoji.
- La prueba AppKit de recarga reprodujo que una acción del gestor de la escena podía desmarcar una tarea ajena en la misma posición. Tras el cambio se preservaron el texto de reemplazo y una acción independiente. Se simuló la sustitución en el editor. Queda probar una escritura coordinada por otra app en disco.
- Se comprobaron alineación, fila corta, barra vertical escapada y búsqueda de «cafe» en «Café | té». En las dos betas se autorizó un PNG con acento y espacio en el nombre y se verificó su etiqueta. Una URL remota mostró el aviso de rutas locales. Las pruebas automáticas cubrieron también imágenes dañadas, grandes, ausentes, enlaces simbólicos, rutas inválidas y selección de otro archivo.

### Libro sintético

Con 4.218.256 bytes, 1.500 capítulos y 60 tablas, la Beta 3 agotó dos veces el tiempo de respuesta de la automatización al buscar la última línea. El muestreo del hilo principal mostró que el salto a una fila inexistente generaba comparaciones reiteradas del texto completo. La búsqueda terminó finalmente. En la Beta 4 la misma frase apareció al final en dos recorridos sin agotar el tiempo. La navegación pasó de 1/54.000 a 54.000/54.000 y regresó. Buscar «quimica» llegó a la celda de la tabla 60/60. La huella del libro quedó intacta.

Medianas en ms de tres ejecuciones alternadas por versión del banco optimizado de 4.140.390 bytes, 1.500 capítulos y 54.000 coincidencias. Es un documento distinto al del recorrido manual.

| Medición independiente | Beta 3 | Beta 4 |
| --- | ---: | ---: |
| Esquema | 390 | 182 |
| Análisis de bloques | 3.029 | 1.818 |
| Cálculo de coincidencias | 241 | 255 |
| Diseño inicial | 189 | 12 |
| Contenido disponible tras el diseño inicial | 1.750 | 2.106 |
| Turno más largo del hilo principal observado durante la preparación | 194 | 31 |

La mejora más clara es la respuesta de la interfaz. Los tiempos de preparación variaron entre 1,45 y 2,55 s en la Beta 3 y entre 1,22 y 2,40 s en la Beta 4. Estos datos no demuestran que el libro abra antes. Quedan un libro real, memoria durante uso prolongado, VoiceOver hablado y macOS 26.4.

## MarkD 1.1 Beta 3 (build 32) · 2026-12-14

En macOS 27.3 con Xcode 27.2 y Apple Silicon pasaron Release, trece suites y la comprobación de metadatos. El DMG local contiene MarkD Beta con firma Apple Development, identificador separado y sin catálogo estable. Se verificaron la integridad del DMG, la firma, el diseño y la igualdad de la app montada con la copia de prueba. La beta carece de notarización para distribución pública.

En las builds 30 y 31, marcar una tarea en la ventana real podía perder el historial de Deshacer. En la copia extraída del DMG 32, la primera casilla cambió de estado, se guardó, se deshizo y se rehizo. RAW mostró el marcador marcado. Buscar «cafe» encontró «Café y lectura» en la tabla. Tras cerrar Buscar, deshacer y guardar, el archivo coincidió byte por byte con el original. Se abrió la imagen local mediante el selector y se verificaron las etiquetas y los valores de los controles. Al reabrir desde Recientes en la misma sesión se conservaron las dos casillas y la imagen.

Con `script/benchmark_large_document.sh`, una ejecución sintética de 1.500 capítulos y 4.140.390 bytes midió 1,68 s hasta disponer de Vista previa, 153 ms de búsqueda y 220 ms para el turno más largo observado de la interfaz. Son mediciones separadas. Aún puede haber pausas perceptibles. Queda contrastar con un libro real y medir desplazamiento y memoria.

Pendiente en esta beta el recorrido manual de dos ventanas y cambios externos de la [prueba de tareas](../Tests/PreviewTaskRegression.md), volver a probar el ancho compacto en la app, VoiceOver hablado y macOS 26.4.

## MarkD 1.0.2 (build 29) · 2026-12-14

La compilación Release arm64, las doce suites y los metadatos terminaron con código 0. La prueba de filas cubre la primera y la última, filas distantes, huecos y varias coincidencias por fila. Las suites de desplazamiento y documentos comprueban la búsqueda y las listas en vistas nativas.

En una lista sintética con 50.000 coincidencias, la mediana de cinco recorridos de 1.000 consultas de fila pasó de 29,60 ms con el filtro a 0,20 ms con búsqueda binaria. Otra ejecución de `script/benchmark_preview_search.sh` dio 0,41 ms. La medición aísla la localización por fila y excluye el análisis del libro, el diseño y el dibujo de la ventana.

La app conserva el identificador, el catálogo, la clave pública y los permisos de la build 28. Apple aceptó el instalador sin incidencias. Se validaron el ticket adjunto, la firma de la app y del DMG, Gatekeeper en ambos, el contenido montado contra el original y el diseño del instalador. Las firmas del catálogo candidato y del DMG pasaron la verificación con la clave pública estable. La instalación a través del catálogo público se comprueba después del despliegue.

## MarkD 1.0.1 (build 28) · 2026-12-13 y 14

Pasaron doce suites y metadatos. El DMG firmado con Developer ID y notarizado pasó validación del ticket y Gatekeeper. El catálogo público y el instalador descargado coincidieron con los archivos verificados y pasaron la comprobación de firmas de Sparkle. La app instalada guardó el documento sintético y recuperó el cambio desde Recientes tras reiniciar. Buscar actualizaciones indicó que la 1.0.1 era la versión más reciente.

El ensayo 26 → 27 fue local, con otro catálogo y otra clave. La consulta de la 28 no prueba todavía la instalación de una actualización pública. La comprobación de la etiqueta antes de alinear la rama principal el 14 de diciembre terminó con código 0 en Gitleaks, TruffleHog y Semgrep. Semgrep analizó 87 archivos y omitió una imagen grande. La cobertura de Swift y shell es genérica.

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
