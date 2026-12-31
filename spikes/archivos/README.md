# Prueba de archivos

Prototipo desechable de la spec 033. Comprueba `pdfrx` 3.9.2 y `desktop_drop` 0.8.4 con Flutter 3.50.4, `multiview_desktop` y Electron 26.

```
tool/run.sh mac
tool/run.sh electron
```

Al abrir se examina sola. Después se arrastran archivos a la ventana.

## Resultados

| Qué | Resultado |
|---|---|
| `desktop_drop` 0.9.2 | No sirve: exige `cross_file` 0.4 y `file_selector` 1.1.0 usa la 0.3 |
| Motor web de `pdfrx` en el V8 de Electron 26, sin ventana | 200 páginas a 1920 × 1080: mediana de 6 ms, memoria estable en 166 MB. Distingue un PDF con contraseña de uno dañado |
| El motor web, sin internet | Va incluido en la compilación |
| Mac, PDF con ventana | 200 páginas a 1920 de ancho: mediana de 3 ms, peor de 118 ms. Rechaza el dañado y el que tiene contraseña |
| `desktop_drop` 0.8.4 con `file_selector` 1.1.0 y `multiview_desktop`, en Mac | Compila y abre |
| Arrastrar archivos en Mac | No se instala solo con `multiview_desktop`: necesita `OperatorRegistrar`, que está en la app (ADR 0003) |
| Electron 26, PDF con ventana y sin red | 200 páginas a 1920 de ancho: mediana de 16 ms, peor de 752 ms. Rechaza el dañado y el que tiene contraseña |
| Arrastrar archivos en Electron | Funciona |
