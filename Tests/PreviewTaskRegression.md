# Casillas y edición con DocumentGroup

Usar una copia aislada de la beta y un archivo sintético guardado. Mantener la estable y los documentos de uso personal fuera del ensayo. El banco de AppKit por sí solo no reproduce las actualizaciones de estado de DocumentGroup.

```markdown
# Capítulo

- [ ] Revisar el capítulo
- [x] Guardar los cambios

| Capítulo | Minutos |
| :--- | ---: |
| Café y lectura | 25 |
```

1. Abrir desde Recientes en Bienvenida. Cambiar a Vista previa y comprobar el nombre y el valor de cada casilla.
2. Activar la primera casilla, guardar con ⌘S y verificar que el primer marcador sea `[x]` y que el segundo permanezca igual.
3. Deshacer con ⌘Z y rehacer con ⇧⌘Z. La primera casilla debe pasar de marcada a desmarcada y de vuelta a marcada. Confirmar el resultado en RAW.
4. Volver a Vista previa, buscar «cafe» y comprobar el resultado en la tabla. Cerrar Buscar, deshacer, guardar y comparar los bytes con el original.
5. Repetir con dos documentos y una edición anterior en el primero. Con Buscar enfocado, Deshacer debe afectar a la consulta. Ninguna operación debe modificar el documento inactivo.
6. Volver a abrir el archivo desde Recientes. Comprobar el estado original. Si se sustituye el archivo externamente, nunca aplicar una operación del historial anterior al contenido nuevo.
