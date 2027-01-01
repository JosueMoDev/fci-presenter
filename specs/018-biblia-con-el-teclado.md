# 018 - La Biblia con el teclado

Estado: **terminada, probada en la app real el 2026-12-30**

Ajustada el 2026-12-30, después de probarla: sin recuadro, con la marca del clic y las flechas desde el capítulo abierto.

Segunda etapa de `docs/accesibilidad.md`. Amplía la ventana de la spec 016.

## Problema

- En la ventana de libros se puede buscar escribiendo, pero para recorrer la lista o elegir un capítulo a la vista hace falta el ratón.
- Con el capítulo abierto no hay un versículo listo para proyectar. Con el teclado hay que saber su número.
- Agregar un versículo a Mi servicio solo se puede con doble clic.

## Comportamiento

### Ventana de libros

- `↓` y `↑` pasan al libro siguiente o anterior, y a la derecha se ven sus capítulos. Funciona sin salir de **Buscar libro**; con una búsqueda, recorre solo los resultados.
- `⌥→` y `⌥←` pasan al capítulo siguiente o anterior. `⌥↓` y `⌥↑` bajan o suben una fila; si no hay un capítulo justo ahí, no se mueven.
- El capítulo marcado tiene un borde morado. El que está abierto en el lector sigue relleno. Uno puede tener los dos.
- Al elegir un libro queda marcado su capítulo 1 o, si es el que se está leyendo, el capítulo abierto.
- Al escribir un número, como `juan 3`, queda marcado ese capítulo.
- Enter abre el capítulo marcado y cierra la ventana. Con `juan 3 16` abre en ese versículo, salvo que después se marque otro capítulo o libro.
- Todo se detiene en los extremos y sigue avanzando con la tecla presionada. Lo elegido siempre queda a la vista.
- `←` y `→` solas, y `⌘←` y `⌘→`, siguen moviendo el cursor en el campo. `⌥←` y `⌥→` dejan de saltar palabras, solo en este campo.
- Los avisos de la spec 016 siguen igual.

### Primer versículo listo

- Al abrir un capítulo, su primer versículo queda con foco y se ve igual que al hacerle clic: resaltado y subrayado. Todavía no se proyecta. Si se pidió un versículo, el foco queda en ese.
- Vale para cualquier forma de abrir un capítulo. El Génesis 1 con el que empieza la app no lleva foco, para que un Enter suelto no proyecte nada.
- Si ya hay en vivo un versículo de ese capítulo, no hay foco al abrirlo, salvo que se pida otro versículo.
- El teclado queda fuera de los buscadores, para que Enter llegue al versículo.

### Usar y mover el foco

- Enter proyecta el versículo con foco. `↓` y `↑` proyectan directamente el siguiente o el anterior, aunque antes estuviera en vivo una canción u otro capítulo.
- Al proyectar, el resaltado y el subrayado siguen siempre al versículo en vivo, también al moverse con las flechas, y el texto se desplaza con él.
- `⌘↓` y `⌘↑` mueven el foco sin proyectar. Sin foco, empiezan junto al versículo en vivo; si no hay uno en ese capítulo, en el primero.
- `⌘Enter` agrega el versículo con foco a Mi servicio sin proyectarlo, con el mismo aviso que el doble clic.
- Escape quita el foco.
- Si ya hay en vivo un versículo de ese capítulo, el foco que se mueve con `⌘` se ve en letra morada, para distinguirlo. Las flechas sin `⌘` mueven lo que está en vivo y dejan ese foco donde estaba. Así se puede dejar listo un versículo mientras se proyecta otro.
- Proyectar con un clic o con un número quita el foco.
- Los versículos unidos, como `2-3`, son un solo paso. En los extremos se detiene.
- El versículo con foco siempre queda a la vista.
- Al cambiar de versión, el foco sigue en el mismo versículo.

### Convivencia con lo demás

- Moverse por la ventana, abrir un capítulo y mover el foco no cambian lo que está en vivo.
- Con un número a medio escribir, Enter y Escape son para el número, como hoy.
- El foco solo responde si el capítulo está a la vista, en Biblia o en Mi servicio, y no hay una ventana abierta.
- En un buscador con texto, `⌘↑` y `⌘↓` mueven el cursor. Si está vacío, salen de él y mueven el foco.
- Los clics funcionan como hoy.
- En Windows y Linux, `Ctrl` reemplaza a `⌘` y `Alt` a `⌥`.

## Criterios

### Ventana

- CA-01: `↓` y `↑` recorren los 66 libros en orden, muestran sus capítulos y se detienen en los extremos.
- CA-02: con una búsqueda recorren solo los resultados, sin perder lo escrito.
- CA-03: `⌥` con las cuatro flechas recorre los capítulos, por uno y por fila, y se detiene en los extremos.
- CA-04: el libro y el capítulo marcados siempre quedan a la vista, también en Salmos.
- CA-05: al cambiar de libro queda marcado el capítulo 1, o el abierto si es el libro que se lee.
- CA-06: Enter abre el capítulo marcado y cierra la ventana. `juan 3`, `⌥→` y Enter abre Juan 4.
- CA-07: `juan 3 16` y Enter abre Juan 3 con el foco en el 16.
- CA-08: ninguna tecla de la ventana cambia lo que está en vivo, ni el Enter que abre el capítulo, aunque se deje presionado.

### Versículos

- CA-09: al abrir un capítulo, su primer versículo queda con foco y a la vista, sin proyectarse. Si ya hay uno en vivo de ese capítulo, no hay foco.
- CA-10: Enter proyecta el versículo con foco, y `↓` sigue con el siguiente.
- CA-11: al iniciar la app, Enter no proyecta nada.
- CA-12: `⌘↓` y `⌘↑` recorren los versículos sin proyectar y se detienen en los extremos.
- CA-13: `⌘Enter` agrega el versículo a Mi servicio, avisa y no proyecta.
- CA-14: Escape, un clic o un número quitan el foco. Con un versículo de ese capítulo en vivo, las flechas sin `⌘` lo dejan donde estaba.
- CA-15: con un número a medio escribir, Enter proyecta el número y no el foco.
- CA-16: al escribir en un campo, con una ventana abierta o sin el capítulo a la vista, el foco no se proyecta ni se mueve.
- CA-17: el foco se conserva al cambiar de versión, y funciona en un capítulo abierto desde Mi servicio.

### Ambas partes

- CA-18: el foco al abrir se ve como un clic, la marca sigue a lo que está en vivo y el foco preparado con `⌘` se distingue, en el tema claro y en el oscuro.
- CA-19: los clics en libros, capítulos y versículos funcionan como hoy.
- CA-20: con un capítulo recién abierto, `↓` proyecta desde su foco. Con Escape, o en otra pestaña, las flechas mueven lo que ya estaba en vivo.

## Límite

Termina cuando, desde `⌘L`, se puede llegar a cualquier capítulo, recorrer sus versículos, proyectarlos y agregarlos a Mi servicio sin ratón.

## Fuera de alcance

- Pasar de capítulo o cambiar de versión con el teclado dentro del lector.
- Recorrer los resultados al buscar palabras, y las listas de Música y Anuncios.
- El foco en las líneas de canciones y anuncios.
- Elegir varios versículos a la vez.
