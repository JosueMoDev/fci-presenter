# 036 - Pasar las imágenes solas

Estado: **propuesta**. Espera la aprobación del equipo.

Continúa la spec 033, que dejó esto fuera de alcance.

## Problema

Para mostrar varias fotos seguidas, alguien tiene que quedarse en la computadora y pulsar una tecla en cada una.

## Comportamiento

- Al abrir un grupo de dos o más imágenes, sobre sus miniaturas hay una opción **Pasar solas**: No, 3 s, 5 s o 10 s. Al inicio está en No, como hoy.
- El tiempo es el mismo para todas las imágenes del grupo. Cada grupo recuerda el suyo, también al reabrir la app.
- Elegir un tiempo no proyecta nada. Empieza al proyectar el grupo, con Reproducir o con un clic en una imagen.
- Después de la última vuelve a la primera, y sigue hasta que el operador la detenga.
- Mientras corre, el panel de las pantallas muestra un botón para pausar o seguir, a la vista en todas las pestañas. Espacio hace lo mismo, si ningún botón tiene el foco.
- Las flechas, los números y un clic siguen funcionando. La imagen elegida dura su tiempo completo y de ahí continúa.
- Cambiar el tiempo con el grupo en vivo se aplica de inmediato, desde la imagen actual.
- «Solo fondo» lo pausa, y al devolverlo sigue. Limpiar o proyectar otra cosa lo detiene.
- El tiempo se cuenta desde que la imagen aparece. Si la siguiente no está lista, se queda la actual, y una que no se puede abrir se salta.

## Criterios

- CA-01: con 3, 5 o 10 segundos, cada imagen dura ese tiempo y pasa a la siguiente sin parpadeo.
- CA-02: el tiempo elegido se guarda por grupo y sigue ahí al reabrir la app.
- CA-03: elegir o cambiar el tiempo nunca proyecta un grupo que no está en vivo.
- CA-04: después de la última vuelve a la primera.
- CA-05: se puede pausar y seguir desde el panel, con el ratón y con el teclado.
- CA-06: pasar a mano reinicia el tiempo de esa imagen.
- CA-07: «Solo fondo» lo pausa. Limpiar o proyectar otra cosa lo detiene, y nunca cambia lo que se proyectó después.
- CA-08: con «Proyectar en…», el grupo avanza en esa pantalla y las demás no cambian.
- CA-09: al recuperar la sesión, la imagen vuelve en pausa.
- CA-10: funciona igual en la versión para High Sierra.

## Límite

Termina cuando un grupo de fotos se proyecta solo, sin que nadie toque la computadora.

## Fuera de alcance

- Un tiempo distinto para cada imagen, u otros tiempos además de 3, 5 y 10 segundos.
- Pasar solas las páginas de un PDF, las líneas de una canción o los versículos.
- Transiciones y música de fondo.

## Decisiones técnicas

- El reloj vive en el panel y envía los comandos de siempre. El motor y las salidas no cambian.
- El tiempo se guarda junto con el grupo, en la base de datos.
