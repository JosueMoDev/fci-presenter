# 050 - El fondo de cada canción

Estado: **terminada**. Aprobada e implementada el 2027-01-01, con los tests en verde. El equipo la dio por cerrada el 2027-01-01. En la iMac con High Sierra se revisa en el ensayo de la spec 030.

Une las specs 045 (fondos en movimiento) y 049 (fondos para las canciones). Donde se contradigan, vale esta.

## Problema

Los fondos en movimiento están escondidos en el fondo general, y las imágenes de la 049 son las mismas para todas las canciones. El equipo quiere elegir en un solo lugar el fondo de cada alabanza: una animación, una imagen o nada.

## Comportamiento

### La ventana

- El botón **Fondos** de una canción abre la ventana **Fondo de la canción**, con un selector de tres opciones: **Animación**, **Media** y **Ninguno**.
- **Animación:** muestra solo las cuatro animaciones, en tarjetas grandes de dos por fila, con su dibujo y su nombre. La elegida lleva borde morado y un visto. Debajo están **Ritmo** y **Tranquilo**.
- **Media:** muestra todas las imágenes de la carpeta de la app. Se marca una, o varias que van cambiando, con los tiempos de la spec 049. Ahí también se agregan nuevas.
- **Ninguno:** la canción usa el fondo general.
- Abre en la opción que tiene la canción. Una canción sin elección abre en Ninguno.
- **Guardar** aplica el cambio y cierra la ventana. Cerrar sin guardar no cambia nada.

### Cada canción lo suyo

- Cada canción guarda su elección, con su imagen o su animación y su ritmo.
- Al agregar una canción, después de guardarla se abre esta ventana, en Ninguno. Se puede cerrar sin elegir.
- Las canciones que ya existen y las importadas empiezan en Ninguno.

### En la pantalla

- Al proyectar la canción sale su fondo. Al proyectar otra cosa o limpiar vuelve el fondo general.
- El fondo general es el que esté elegido: un color, una imagen o varias que cambian solas.
- Las animaciones son solo para las alabanzas: se quitan del cuadro del fondo general.
- La animación va detrás de la letra, que se lee siempre, con las reglas de la spec 045: sin destellos, al mismo compás en todas las pantallas y quieta si el sistema pide reducir movimiento.
- Cambiar el fondo de la canción en vivo se ve de inmediato, sin tocar la letra.

### Cuando falta algo

- Si la imagen de una canción no se puede abrir, se usa el fondo general y se avisa en la canción.
- Una imagen usada por alguna canción no se puede borrar, y se dice cuál la usa.

## Criterios

- CA-01: la ventana tiene Animación, Media y Ninguno, y cada una muestra solo lo suyo.
- CA-02: cada canción guarda su elección, y cambiar una no cambia las demás ni el fondo general.
- CA-03: con Ninguno sale el fondo general: color, imagen o varias.
- CA-04: con Animación sale la elegida, con el ritmo guardado.
- CA-05: con Media sale la imagen elegida, o van cambiando si son varias.
- CA-06: al proyectar otra cosa o limpiar vuelve el fondo general.
- CA-07: después de guardar una canción nueva se abre la ventana. Al editar una, no.
- CA-08: cerrar sin guardar no cambia nada.
- CA-09: la elección sigue al reabrir la app, al editar la letra y al mover la carpeta de imágenes.
- CA-10: una biblioteca anterior se abre con todas sus canciones en Ninguno, sin perder nada.
- CA-11: con «Proyectar en…», solo cambia la pantalla que muestra la canción.
- CA-12: todo se puede hacer con el teclado y cabe en la ventana más pequeña.
- CA-13: funciona igual en la versión para High Sierra.

## Límite

Termina cuando el operador elige el fondo de una canción en una sola ventana y sale solo cada vez que se proyecta.

## Fuera de alcance

- Que la app escuche la música: el ritmo se marca con el botón.
- Imágenes con movimiento (GIF o video).
- Elegir el fondo de varias canciones a la vez.
- Cambiar los colores de la animación: usa los del último color elegido.

## Decisiones técnicas

- La elección se guarda con la canción. Lleva la migración 10 de la base.
- Se reutilizan la ventana, la rotación de imágenes y el dibujo de las specs 043, 045 y 049.
- Se retiran la selección común de la spec 049 y «Con cada canción» de la 045, que ya no hacen falta.
