# 043 - Fondos que cambian solos

Estado: **terminada**. Aprobada e implementada el 2027-01-01, con los tests en verde. El equipo la dio por cerrada el 2027-01-01. Con los dos modos: por tiempo y por canción. En la iMac con High Sierra se revisa en el ensayo de la spec 030.

Continúa la spec 007, que usa una sola imagen como fondo.

## Problema

El fondo es una sola imagen durante todo el culto. Para variarlo, alguien tiene que abrir la ventana de imágenes y elegir otra a mano.

## Comportamiento

### Elegir varias

- La ventana de imágenes tiene un botón **Elegir varias**. Sin pulsarlo, todo sigue como hoy: un clic usa esa imagen y cierra la ventana.
- Al pulsarlo, un clic en una imagen la marca o la desmarca. Las marcadas se ven con un visto y se dice cuántas son.
- Abajo se elige cuándo cambian: cada 30 s, 1 min, 5 min o 10 min, o **Con cada canción**. Al inicio está en 1 min.
- **Usar como fondo** las pone y cierra la ventana. Se activa con dos o más marcadas. Cancelar no cambia nada y vuelve a elegir una sola.
- Al volver a abrir la ventana aparecen marcadas las del grupo en uso, con su tiempo, para cambiarlas.

### En la pantalla

- Empieza con una de las elegidas al azar y cambia a otra cada vez que se cumple el tiempo.
- Con cada canción, cambia al proyectar una canción distinta de la última. Pasar de línea, limpiar, o volver a la misma canción después de un versículo, no la cambia.
- El orden es al azar, pero salen todas antes de repetir, y nunca sale la misma dos veces seguidas.
- El cambio es un fundido suave, detrás del texto. No toca la letra ni lo que está en vivo. En las vistas previas del panel cambia de una vez, para dedicar la computadora a la proyección.
- Todas las pantallas que usan ese fondo muestran la misma imagen al mismo tiempo.
- Mientras un PDF, una foto o un video cubre la pantalla, el fondo no cambia. Al quitarlo, el tiempo empieza de nuevo.
- Elegir una sola imagen o un color termina el grupo.
- El botón de fondo muestra la imagen del momento y dice cuántas son.

### Cuando falta algo

- La imagen siguiente se prepara antes de mostrarse. Si no está lista, se queda la actual.
- Una imagen dañada o borrada se salta. Si solo queda una que sirve, se queda fija. Si no queda ninguna, se usa el fondo morado y se avisa, como hoy.
- Una imagen del grupo en uso no se puede borrar.
- Al reabrir la app vuelve el grupo, con su tiempo.

## Criterios

- CA-01: sin pulsar Elegir varias, un clic usa una imagen, igual que antes.
- CA-02: se pueden marcar y desmarcar varias, y Usar como fondo necesita al menos dos.
- CA-03: cancelar o cerrar la ventana no cambia el fondo.
- CA-04: el fondo cambia al cumplirse el tiempo elegido.
- CA-05: salen todas antes de repetir y nunca la misma dos veces seguidas.
- CA-06: el cambio no modifica el texto en vivo y nunca deja la pantalla vacía.
- CA-07: todas las salidas que usan ese fondo muestran la misma imagen.
- CA-08: con un PDF, una foto o un video en pantalla, el fondo no cambia.
- CA-09: una imagen dañada o borrada se salta sin interrumpir.
- CA-10: el grupo y su tiempo vuelven al reabrir la app, y también después de mover la carpeta. Una sesión guardada antes de esta spec se abre igual.
- CA-11: solo quedan en memoria la imagen actual y la siguiente.
- CA-12: todo se puede hacer con el teclado.
- CA-13: funciona igual en la versión para High Sierra.
- CA-14: con cada canción, el fondo cambia al proyectar una canción distinta, y no al pasar de línea ni al volver a la misma.

## Límite

Termina cuando el operador elige varias imágenes y el fondo cambia solo entre ellas, sin que nadie toque la computadora.

## Fuera de alcance

- Guardar varios grupos con nombre.
- Una imagen fija para cada canción, o cambiar con cada línea.
- Elegir el orden, u otros tiempos.
- Grupos distintos en cada pantalla.

## Decisiones técnicas

- El reloj vive en el panel, como en la spec 036. El motor de proyección no cambia.
- El grupo se guarda con la sesión, por nombre de archivo. No hace falta migrar la base.
