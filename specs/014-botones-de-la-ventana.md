# 014 - Botones de la ventana

Estado: **aprobada el 2026-12-29, implementada, pendiente de probar en la app real**

## Problema

La ventana principal no muestra los botones de macOS. No se puede cerrar, minimizar ni agrandar con el ratón.

La causa está en `multiview_desktop`: oculta los botones mientras arranca y solo los devuelve si la app se lo pide.

## Comportamiento

- La ventana principal tiene los tres botones de macOS, en su lugar habitual, y su barra con el nombre de la app.
- **Minimizar** guarda la ventana en el Dock. Las salidas siguen mostrando lo que está en vivo. Un clic en el Dock la devuelve.
- **Agrandar** la pone en pantalla completa, y vuelve a su tamaño con el mismo botón. Las salidas no cambian.
- **Cerrar** termina la app y sus salidas.
  - Si no hay salidas abiertas, cierra sin preguntar.
  - Si hay alguna abierta, pide confirmar: «Hay pantallas de proyección abiertas. Si cierras, dejan de mostrar el contenido.» La opción marcada es Cancelar.
- `Cmd+Q` y **Salir** del menú siguen la misma regla que el botón de cerrar.
- Las salidas siguen sin botones ni barra.

## Criterios

- CA-01: la ventana principal muestra los tres botones y responden.
- CA-02: minimizar y restaurar no cambian lo que está en vivo, y al volver el teclado funciona.
- CA-03: agrandar y volver no cambian las salidas.
- CA-04: sin salidas abiertas, cerrar termina la app sin preguntar.
- CA-05: con una salida abierta, cerrar pide confirmar, y Cancelar no cambia nada.
- CA-06: al confirmar se cierran las salidas y termina la app. Al reabrir vuelve la última sesión.
- CA-07: `Cmd+Q` sigue las mismas reglas que el botón de cerrar.
- CA-08: las salidas no muestran botones ni barra.

## Límite

Termina cuando la ventana principal se puede cerrar, minimizar y agrandar sin interrumpir por accidente lo que está en vivo.

## Fuera de alcance

- Recordar el tamaño y la posición de la ventana.
- Barra o botones con diseño propio.
- Mantener la app abierta sin ventana principal.

## Decisiones técnicas

- Los botones se piden en `run_operator_app.dart`, dentro de `packages/display`. No se modifica el plugin.
- El botón de cerrar sigue el mismo camino que `Cmd+Q`, porque el cierre propio del plugin apaga las salidas antes de poder preguntar.
- Si la ventana está minimizada, `Cmd+Q` la restaura para que la pregunta se vea.
- La confirmación usa el diálogo que ya existe en la app.
- CA-01, CA-02, CA-03, CA-07 y CA-08 se confirman a mano en la app real.
