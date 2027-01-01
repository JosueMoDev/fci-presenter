# 049 - Fondos para las canciones

Estado: **terminada**. Aprobada e implementada el 2027-01-01, con los tests en verde. El equipo la dio por cerrada el 2027-01-01. En la iMac con High Sierra se revisa en el ensayo de la spec 030.

Continúa la spec 043, que cambia el fondo de todo el culto.

La spec 050 la reemplaza en parte: cada canción elige sus propias imágenes, en lugar de una selección común.

## Problema

El fondo es el mismo para todo. Para que las alabanzas tengan sus propias imágenes hay que cambiar el fondo a mano al empezar a cantar, y devolverlo al terminar.

## Comportamiento

### Elegir

- En la pantalla de una canción abierta, junto a Editar, hay un botón **Fondos**, que al pasar el ratón dice «Fondos para las canciones», parecido al de elegir una imagen de la vista previa.
- Abre la misma ventana de imágenes, con las mismas imágenes de la carpeta de la app. Ahí también se agregan nuevas.
- Se marcan una o varias y se elige cuándo cambian, con las opciones de la spec 043 y una más: **Con cada línea**. Al inicio está en 30 s.
- **Usar en las canciones** las guarda. **Quitar** deja de usarlas.
- La selección es una sola para todas las canciones.

### En la pantalla

- Al proyectar una canción, su fondo pasa a esas imágenes, que van cambiando mientras la canción está en vivo.
- Al proyectar otra cosa o limpiar, vuelve el fondo general, que nunca se pierde.
- El orden es al azar, salen todas antes de repetir, y el cambio entre imágenes es un fundido detrás de la letra. Si el fondo general es un color o uno en movimiento, la entrada y la salida son directas. La letra no se toca.
- Con una sola imagen, queda fija durante las canciones.
- Si no hay imágenes elegidas, las canciones usan el fondo general, como hoy.

### Cuando falta algo

- Una imagen dañada o borrada se salta. Si no queda ninguna, se usa el fondo general y se avisa.
- Una imagen elegida para las canciones no se puede borrar.
- La selección vuelve al reabrir la app.

## Criterios

- CA-01: el botón abre la ventana de siempre, y elegir ahí no cambia el fondo general.
- CA-02: al proyectar una canción sale una de las elegidas, y al proyectar otra cosa o limpiar vuelve el fondo general.
- CA-03: mientras la canción está en vivo cambian según lo elegido, también con cada línea.
- CA-04: salen todas antes de repetir y nunca la misma dos veces seguidas.
- CA-05: el cambio no modifica la letra en vivo ni deja la pantalla vacía.
- CA-06: una imagen dañada o borrada se salta, y una elegida no se puede borrar.
- CA-07: la selección vuelve al reabrir la app y al mover la carpeta. Una sesión anterior se abre igual.
- CA-08: con «Proyectar en…», la pantalla que muestra la canción usa estas imágenes y las demás no cambian.
- CA-09: todo se puede hacer con el teclado.
- CA-10: funciona igual en la versión para High Sierra.

## Límite

Termina cuando el operador elige imágenes desde una canción y salen solo con las canciones, sin que nadie cambie el fondo a mano.

## Fuera de alcance

- Una selección distinta para cada canción.
- Imágenes con movimiento (GIF o video) como fondo. Por ahora, JPG y PNG.
- Quitar los cuatro fondos en movimiento de la spec 045.

## Decisiones técnicas

- Se reutilizan la ventana, el orden al azar y el reloj de la spec 043.
- La imagen de las canciones queda lista en memoria, aparte del fondo general, para que salga junto con la primera línea.
- La selección se guarda con la sesión. No hace falta migrar la base.
