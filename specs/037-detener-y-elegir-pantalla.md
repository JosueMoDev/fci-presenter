# 037 - Detener y elegir pantalla desde Mi servicio

Estado: **terminada**. Aprobada el 2026-12-31 y probada por el equipo en la app.

## Problema

- El botón Reproducir o Proyectar de un elemento lo pone en vivo, pero no lo quita. Hay que buscar Limpiar en el panel, que además cierra lo que estaba abierto.
- Si ninguna pantalla está proyectando, al pulsarlo la congregación no ve nada y la app no lo dice. Hay que ir al panel y encender una.

## Comportamiento

Vale para todos los elementos de Mi servicio: bienvenida, lectura, canciones, predicación, anuncios y archivos.

### Detener

- Mientras un elemento está en vivo y hay una pantalla proyectando, su botón es **Detener**, con el mismo ícono de Limpiar.
- Detener lo quita de lo general: queda solo el fondo. Las pantallas siguen encendidas y el elemento sigue en el servicio.
- No cierra ni mueve lo que esté abierto. En eso se distingue de Limpiar.
- Después el botón vuelve a ser Reproducir o Proyectar, y empieza desde el principio.
- En las filas con «En vivo» (canciones, versículos, puntos, anuncios, ofrendas y visitas) el botón es siempre Detener, aunque no haya pantallas encendidas o se haya corregido el texto. Para enviar el texto corregido se detiene y se proyecta de nuevo (cambio pedido por el equipo el 2027-01-01).
- Un doble clic en Reproducir no lo detiene.
- Si se cambia el texto de la bienvenida o de la predicación mientras está en vivo, el botón sigue en Proyectar, para enviar el texto nuevo sin dejar la pantalla vacía.
- `⌥Enter` hace lo mismo que el botón, como hoy.
- Una pantalla aparte (spec 029) no cambia. Se devuelve desde su tarjeta.

### Elegir pantalla

- Si ninguna pantalla está proyectando y hay alguna conectada, Reproducir abre una ventana: «¿En qué pantalla?».
- Muestra «Todas las pantallas», elegida al abrir, y cada pantalla disponible. Con una sola disponible, muestra solo esa, ya elegida.
- Se elige una opción con un clic o con `↓` y `↑`. **Encender y proyectar** o Enter confirman; Cancelar o Escape no cambian nada.
- Al confirmar, la pantalla se enciende mostrando ya ese elemento, sin que se vea antes lo anterior.
- La bienvenida, la lectura, la tarjeta de la predicación o un archivo que ya estaba en vivo sin pantallas también abre la ventana y conserva la línea en la que iba.
- Si ya hay una pantalla proyectando, no pregunta: proyecta de inmediato, como hoy.
- Si no hay ninguna conectada, queda listo en el panel, como hoy, y un aviso dice que no hay pantallas conectadas.
- Si la elegida se desconecta con la ventana abierta, hay que elegir de nuevo.
- Si no se puede encender, lo avisa. El elemento queda en vivo en el panel.

## Criterios

- CA-01: con una pantalla proyectando, el botón del elemento en vivo es Detener, y el de los demás no cambia.
- CA-02: Detener deja solo el fondo, sin apagar pantallas, sin quitar nada del servicio y sin cerrar lo abierto.
- CA-03: funciona en los seis pasos, también con un video y con imágenes que pasan solas.
- CA-04: un doble clic en Reproducir deja el elemento en vivo.
- CA-05: Detener no cambia una pantalla aparte.
- CA-06: sin pantallas proyectando y con alguna conectada, Reproducir abre la ventana y no proyecta nada hasta confirmar.
- CA-07: confirmar enciende solo lo elegido, y lo primero que se ve ahí es ese elemento.
- CA-08: cancelar no enciende nada ni cambia lo que está en vivo.
- CA-09: con una pantalla proyectando no pregunta.
- CA-10: sin pantallas conectadas, avisa y no abre la ventana.
- CA-11: si la elegida se desconecta o no enciende, lo avisa y la app sigue funcionando.
- CA-12: todo se puede hacer con el teclado, y el lector anuncia Detener y las opciones.
- CA-13: funciona igual en la versión para High Sierra.
- CA-14: una fila que dice «En vivo» ofrece siempre Detener, con el botón y con `⌥Enter`.

## Límite

Termina cuando, desde un elemento de Mi servicio, se puede encender una pantalla, proyectarlo y quitarlo sin ir al panel.

## Fuera de alcance

- Los botones de Música, Biblia y Anuncios.
- Elegir varias pantallas sin que sean todas.
- Apagar pantallas desde Mi servicio, o recordar la última elegida.

## Decisiones técnicas

- `core` y las salidas no cambian: Detener usa el comando de limpiar que ya existe, y encender usa el mismo camino que las tarjetas.
- La ventana reutiliza la de «Proyectar en…», que sigue sin encender pantallas.
- Si un test aprobado contradice este comportamiento, se consulta antes de cambiarlo.
