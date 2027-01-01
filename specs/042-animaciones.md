# 042 - Animaciones

Estado: **terminada**. Aprobada el 2026-12-31, sin Palmas y sin animación sobre PDF y videos, a petición del equipo. Falta Intel, en la prueba general del MVP.

Reemplaza la RF-10 de la spec 026, donde la animación dependía del tipo de anuncio. Los diseños de Jonás son la referencia de aspecto. Muestran la pestaña Anuncios, los tipos y cinco pasos, que no aplican: ver la spec 041.

## Problema

Hoy la única animación es el confeti, y solo sale con un anuncio de Cumpleaños. No se puede poner sobre una canción, un versículo o un video, ni quitarla sin quitar el anuncio.

## Comportamiento

### Botón

- En la tarjeta **Fondo de proyección** hay un botón de dos partes: el nombre de la animación elegida y una flecha.
- El nombre funciona como interruptor. Al presionarlo, la animación aparece sobre lo que se está proyectando. Al volver a presionarlo se quita, y sigue lo que ya estaba.
- Encendido se ve morado; apagado, como los demás botones.
- La flecha abre la ventana **Animaciones**.
- La primera vez está elegido Confeti. La elección se recuerda al reabrir la app, pero siempre empieza apagada.

### Ventana Animaciones

- Muestra las once, cada una con una vista previa en movimiento sobre el fondo actual, su nombre y su ocasión.
- Un clic elige una, sin proyectarla. **Poner** o Enter la enciende y cierra la ventana. Si ya había otra encendida, la reemplaza.
- Cancelar o Escape no cambian nada.

| Animación | Ocasión |
|---|---|
| Confeti | Cumpleaños |
| Nieve | Navidad |
| Corazones | San Valentín |
| Flores | Día de la Madre |
| Corbatas | Día del Padre |
| Aplausos | Reconocimientos |
| Globos | Aniversarios |
| Fuegos artificiales | Año Nuevo |
| Estrellas | Niños y jóvenes |
| Luces suaves | Alabanza |
| Azul y blanco | Independencia |

La ocasión es solo una guía: cualquiera se puede usar en cualquier momento.

### En las pantallas

- Va encima del fondo y de las fotos, y detrás del texto, que siempre se lee completo. También detrás de la cita, de la tarjeta de la predicación y del temporizador.
- Mientras hay una animación, el texto lleva sombra, para que se lea también sobre piezas claras.
- Sobre un PDF o un video no se muestra, porque estorbaría. El botón sigue encendido, y la animación vuelve sola al proyectar otra cosa.
- Se ve en todas las pantallas que proyectan lo general y en sus vistas previas. Una pantalla aparte (spec 029) no la muestra.
- Sigue al cambiar de línea, de canción o de fondo, y también con Limpiar y Solo fondo. Solo se quita con su botón o al finalizar el servicio.
- Encenderla o quitarla no cambia, pausa ni reinicia lo que está en vivo. Cambiar de línea tampoco la reinicia.
- Sin nada en vivo, se ve sobre el fondo.
- Si la computadora pide reducir el movimiento, en el panel se ve quieta. En las pantallas se mueve.
- En la versión para High Sierra, la vista previa del panel se ve siempre quieta, y en la ventana para elegir solo se mueve la elegida. Así la iMac dedica su capacidad a la proyección.

## Criterios

- CA-01: el botón enciende y apaga la animación elegida, y al apagarla queda exactamente lo que estaba en vivo.
- CA-02: se puede poner sobre una canción, un versículo, un anuncio, una foto, el temporizador o solo el fondo. Sobre un PDF o un video no se ve, y vuelve al proyectar otra cosa.
- CA-03: el texto siempre va delante de la animación.
- CA-04: abrir la ventana, elegir y cancelar no cambia las pantallas.
- CA-05: Poner enciende la elegida, y reemplaza a la que estaba.
- CA-06: están las once, y cada una se distingue de las demás.
- CA-07: cambiar de línea, Limpiar y Solo fondo no la quitan ni la reinician.
- CA-08: finalizar el servicio la apaga. Al reabrir la app está apagada, con la misma elegida.
- CA-09: una pantalla aparte no la muestra.
- CA-10: un video en vivo no se pausa ni cambia al ponerla o quitarla.
- CA-11: apagada no consume nada. Encendida, proyectar una línea sigue tardando menos de 100 ms y la memoria no crece.
- CA-12: el botón y la ventana se usan con el teclado, y el lector dice si está encendida y cuál es.
- CA-13: si el panel debe reducir el movimiento, ahí se ve quieta.
- CA-14: funciona sin internet y en la versión para High Sierra, también en la iMac Intel.

## Límite

Termina cuando el operador puede poner y quitar cualquiera de las once sobre lo que se proyecta, sin alterarlo.

## Fuera de alcance

- Dos animaciones a la vez, o una distinta en cada pantalla.
- Cambiar su velocidad, cantidad o colores, o agregar propias.
- Sonido, un atajo de teclado propio, o que se quite sola después de un tiempo.
- Encenderla sola según la fecha o el contenido.

## Decisiones técnicas

- Las dibuja la app con código, como el confeti actual. No se agregan librerías, imágenes ni emojis, para que se vean igual en todas las plataformas.
- Son una capa propia, separada de `ProjectionState`, igual que el fondo. El motor de proyección no cambia, y se quita la animación de `ProjectableContent`.
- Cada animación se define en su propio archivo. Agregar otra no modifica las existentes.
