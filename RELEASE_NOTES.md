# MarkD 1.1 (build 36)

- Vista previa admite tablas, imágenes locales y tareas interactivas con Deshacer.
- Buscar analiza el documento en segundo plano, cancela consultas anteriores y vuelve a mostrar un resultado aunque siga seleccionado.
- Vista previa reutiliza el análisis al cambiar de modo si el documento sigue igual.
- Se verificaron la recarga desde TextEdit, el guardado desde Recientes y la recuperación tras un cierre forzado en la candidata.

# MarkD 1.1 RC1 (build 35, local)

- Candidata de la 1.1 con las mejoras de Vista previa y Buscar de la Beta 5.
- Se verificaron la recarga desde TextEdit, el guardado desde Recientes después de reiniciar y la recuperación de borradores tras un cierre forzado.
- El paquete conserva el nombre MarkD Beta para actualizar la instalación local de pruebas.

# MarkD 1.1 Beta 5 (build 34, local)

- Buscar en Vista previa analiza el documento en segundo plano y cancela las consultas que reemplazas mientras escribes.
- Buscar anterior y Buscar siguiente vuelven a mostrar una coincidencia única aunque te hayas desplazado.
- Al regresar desde Editar o RAW, Vista previa reutiliza el análisis del documento si el contenido sigue igual.

# MarkD 1.1 Beta 4 (build 33, local)

- Buscar en Vista previa evita el bloqueo al saltar a un párrafo lejano en documentos grandes.
- Las tareas también muestran casillas cuando hay un tabulador después de la viñeta o del número.
- Al recargar el documento se descartan las acciones de casillas que pertenecían al contenido anterior.

# MarkD 1.1 Beta 3 (build 32, local)

- Marca tareas desde Vista previa y busca texto en tablas y descripciones de imágenes.
- Abre una imagen local enlazada en su propia línea. Si macOS solicita acceso, elige esa misma imagen. La app puede pedirlo de nuevo al reiniciar.
- Prueba los ejemplos desde Bienvenida → Explorar Markdown. El selector de modos conserva las pestañas nativas y cambia al menú compacto al estrechar la ventana.

# MarkD 1.0.2 (build 29)

- Vista previa prepara las viñetas y la numeración cuando se muestra cada fila. Al buscar en una lista larga, localiza las coincidencias de cada fila sin recorrer la lista completa.
- Desde la 1.0.1, abre **MarkD → Buscar actualizaciones…**. Si usas la 1.0, instala el DMG manualmente una vez.
- Requiere Apple Silicon y macOS 26.4 o posterior.

# MarkD 1.0.1 (build 28)

- La edición estable incorpora el catálogo firmado de actualizaciones. Usa **MarkD → Buscar actualizaciones…** para consultar las próximas versiones.
- Si tienes MarkD 1.0 (build 25), instala 1.0.1 con el DMG para habilitar las actualizaciones desde la app.
- Requiere Apple Silicon y macOS 26.4 o posterior.

# MarkD 1.0 (build 25)

- Recuperación de borradores de documentos guardados y sin nombre. El borrador se abre como copia y conserva el archivo original.
- Guardado inmediato con ⌘S y Archivo → Guardar después de abrir desde Recientes de Bienvenida. La prueba de la app instalada incluyó seis guardados con ⌘S, tres después de reiniciar, y verificación del contenido de la última reapertura.
- Comando **Buscar actualizaciones…** integrado con Sparkle. El piloto Beta 18 → Beta 19 se probó en otra Mac. El canal estable para la 1.0 está pendiente.

El DMG estable se publicó el 7 de diciembre de 2026 con firma Developer ID y notarización de Apple. En una segunda Mac se comprobó que abrió, guardó con ⌘S y conservó la edición al reabrir desde Recientes. [Descarga estable](https://github.com/JAndresVC/MarkD-macOS/releases/tag/v1.0.0) · [Resultados y límites](docs/VALIDATION.md)

# MarkD 0.2.0 Beta 14 (build 14)

Entrega local del 25 de noviembre de 2026. El selector compacto usa el color primario de macOS para que los rótulos de Editar, Vista previa y RAW se lean en los seis temas. La estimación de contraste en capturas pasó de 2,71–3,92:1 a 7,50–14,17:1 al tamaño mínimo en QA aislada.

Pasaron las once suites, la compilación Release y la verificación del instalador local. La app instalada pasó apertura, autoguardado, búsqueda en un libro sintético y selector a 560 puntos de ancho. Al actualizar entre compilaciones con firma local se reprodujo la desaparición de entradas de Recientes. Los archivos de prueba conservaron su contenido. [Resultados y límites](docs/VALIDATION.md).

# MarkD 0.2.0 Beta 13 (build 13)

Entrega funcional del 2026-11-14, comprobada en macOS 27.2.1 con Xcode 27.2 y SDK 27.2.

- Autoguardado periódico nativo con mínimo de un segundo, configurado después del arranque de SwiftUI. Tres muestras por variante dieron medianas de 15,037 s en el control y 1,058 s con la configuración corta, desde iniciar el pegado hasta observar bytes exactos.
- En un cierre programado a los ocho segundos, la variante corta recuperó la línea que perdió el control. El Release final restauró un archivo existente y un documento nuevo sin ruta con contenidos independientes y exactos.
- Undo/Redo, modos, once suites y Release/Analyze aprobados. Un libro sintético de 4,83 MB autoguardó en 4,266 s; Vista previa, búsqueda al capítulo final y Undo/guardar conservaron los bytes esperados.
- El intervalo configurado no garantiza la finalización de la escritura en un segundo ni la recuperación de cada pulsación. macOS 26.4 sigue como mínimo técnico, con ejecución sin validar por falta de entorno de prueba.

El paquete local se genera como `MarkD-0.2.0-Beta-13-Installer.dmg`. Conserva el diseño de MarkD junto a Aplicaciones. Su integridad, layout, solo lectura, metadatos, firma local y payload exacto pasaron. La publicación de este código no distribuye un instalador notarizado. [Validación](docs/VALIDATION.md).

# MarkD 0.2.0 Beta 12 (build 12)

Entrega funcional del 2026-11-10, comprobada en macOS 27.2.1 con Xcode 27.2 y SDK macOS 27.2.

- Abrir desde la bienvenida usa el mismo flujo de `NSDocumentController` que Archivo > Abrir. Corrige el caso reproducido de pérdida de acceso al guardar y preservar versiones después de importar un archivo.
- El recorrido anterior podía escribir los bytes nuevos y, aun así, mostrar permiso denegado y dejar el documento Edited. La validación comprueba tanto contenido como finalización del guardado.
- Diez guardados exactos en el Release corregido, con Undo, cambios de modo, Recientes y reinicio; versiones nativas con los estados esperados. Cancelar Abrir conserva la bienvenida.
- Once suites automáticas, metadatos por separado, Release/Analyze, firma local y DMG aprobados en la entrega. La [regresión de apertura](Tests/DocumentOpeningRegression.md) se ejecuta por separado del runner.

La corrección cubre el caso aislado; siguen pendientes otros documentos/volúmenes y la actualización instalada con uso diario. No cambian FileDocument, autosave, permisos del disco ni entitlements. Detalles y límites: [Validación](docs/VALIDATION.md).

El paquete local se llama `MarkD-0.2.0-Beta-12-Installer.dmg` y conserva el diseño de MarkD junto a Aplicaciones sobre fondo claro. Usa firma local para pruebas, sin Developer ID, notarización ni distribución pública de instaladores.

## Beta 11 y presentación del instalador

Beta 11, entregada el 2026-10-30, corrigió el contraste del texto seleccionado al perder el foco en Editar/RAW. Mantiene el fondo de selección nativo y usa texto semántico del sistema; la selección de Vista previa conserva sus colores del tema. Se comprobó con seis temas y foco activo/inactivo.

El 2026-11-09 cambió la presentación del DMG a MarkD y Aplicaciones con una flecha central. Esa imagen conservó exactamente la app Beta 11 y su número de build. Las herramientas del instalador se aíslan en desarrollo, con versiones y hashes fijados.

## Beta 10

Entregada el 2026-10-13. Las filas de listas grandes se construyen bajo demanda; Buscar materializa una fila distante antes de revelar la coincidencia. Se comprobó búsqueda hasta el final de listas sintéticas con viñetas y numeradas.

La sonda de 1.000 filas pasó de una mediana de pausa UI de 1.172,54 ms a 40,29 ms, con tres muestras por variante. No representa el tiempo de apertura de cualquier libro. También se comprobó navegación al encabezado final con Reducir movimiento activo; la sesión hablada de VoiceOver sigue pendiente.

## Beta 9

Entregada el 2026-10-04. Corrigió el bloqueo de Vista previa con documentos grandes mediante bloques bajo demanda y análisis del texto/esquema en segundo plano. Conserva editor, Undo y guardado nativos.

- Cancelación de análisis obsoletos y fuente UTF-8 exacta.
- Búsqueda distante y navegación del esquema solicitada durante carga.
- Navegación del esquema respetando la preferencia de Reducir movimiento.
- Regresión de Vista previa y benchmark de documentos grandes.
- Once suites más metadatos: 12/12 comprobaciones, salida 0; Debug/Analyze, Release, UI aislada y DMG aprobados en esa entrega.

Sonda de 4,14 MB: 28,09 s antes frente a aproximadamente 1,39 s hasta contenido disponible después. El indicador inicial apareció en 67 ms; no confundirlo con el documento listo ni interpretarlo como garantía para cualquier archivo.

## Entregas anteriores

| Beta | Cambio principal |
| --- | --- |
| 8 | BOM UTF-8 exacto, primer encabezado/código y pruebas unificadas de seguridad documental |
| 7 | Unicode exacto, recarga del modelo al editor y limpieza de Undo obsoleto |
| 6 | Búsqueda Unicode/rendimiento, análisis reutilizado y contraste de bienvenida |
| 5 | Bienvenida, guía, creación/apertura y recientes |
| 4 | Buscar sin foco inicial, ventana activa y respeto de hojas modales |
| 3 | Selector nativo de macOS 27 con compatibilidad y menú compacto |
| 2 | Numeración extrema, foco RAW, scroll de resultados y navegación por saltos de línea |

La preparación del 2026-11-12 conserva el código y la identidad Beta 12; sus pruebas de compilación, suites y empaquetado se documentan por separado y no repiten estos recorridos UI. La recuperación anterior al autosave, VoiceOver hablado, runtime 26.4 y las validaciones restantes para RC1 continúan pendientes. Las entregas anteriores conservan sus fechas de verificación.
