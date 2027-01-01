# 019 - Versiones de la Biblia con el teclado

Estado: **terminada, probada en la app real el 2026-12-30**

Amplía la etapa de Biblia de `docs/accesibilidad.md`.

## Problema

Para cambiar la versión de la Biblia hay que usar el ratón.

## Comportamiento

- En la pestaña Biblia, `⌥→` pasa a la versión siguiente, en el orden de los botones. `⌥←` pasa a la anterior.
- Da la vuelta: después de la última sigue la primera.
- Hace lo mismo que un clic en el botón: se queda en el mismo capítulo y con el mismo versículo marcado.
- Si hay en vivo un versículo de ese capítulo, la proyección también cambia de versión, como hoy con el clic. Si está en vivo otra cosa, no cambia.
- Si la nueva versión no tiene ese versículo, lo que está en vivo se queda y sale el aviso de hoy.
- También funciona mientras se ven los resultados de una búsqueda: los busca en la nueva versión.
- Cada pulsación cambia una sola vez, aunque se deje la tecla presionada.
- En un buscador con texto, `⌥←` y `⌥→` saltan de palabra, como en cualquier app de Mac. En uno vacío cambian la versión.
- En otras pestañas o con una ventana abierta no hace nada.
- `⌥ ← →` se muestra junto a los botones de versión.
- En Windows y Linux, `Alt` reemplaza a `⌥`.
- En la ventana de libros, `⌥` con las flechas sigue moviéndose por los capítulos.
- Se aprobó con `⌘⇧` y las flechas. El mismo día se cambió a `⌥`, a petición del equipo, para que no se confunda con el cambio de pestaña.

## Criterios

- CA-01: `⌥→` recorre las versiones en el orden de los botones y da la vuelta. `⌥←` lo hace al revés. Ninguna cambia de pestaña.
- CA-02: conserva el capítulo y el versículo marcado, y no proyecta nada si no hay nada en vivo.
- CA-03: con un versículo de ese capítulo en vivo, cambia el texto y la cita en pantalla. Con una canción en vivo, no cambia nada.
- CA-04: si falta el versículo, lo que está en vivo se queda y se avisa.
- CA-05: dejar la tecla presionada cambia una sola versión.
- CA-06: en un buscador con texto saltan de palabra y no cambian la versión. En uno vacío sí la cambian.
- CA-07: en otra pestaña o con una ventana abierta no cambia nada.
- CA-08: con una sola versión disponible no hace nada.

## Límite

Termina cuando, en la pestaña Biblia, se puede llegar a cualquier versión con `⌥→` y `⌥←`, con el mismo resultado que un clic.

## Fuera de alcance

- Cambiar la versión por defecto. Eso está en Ajustes.
- Un atajo directo para cada versión.
- Cambiar la versión desde Mi servicio.
