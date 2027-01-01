# 016 - Buscador de libros

Estado: **terminada; aprobada el 2026-12-29 y probada en la app real**

## Problema

En la ventana de libros y capítulos hay que recorrer los 66 libros para encontrar uno. Además, el contenido queda pegado a los bordes, y la última fila de capítulos se ve cortada.

## Comportamiento

### Buscador

- Arriba de la lista de libros hay un campo **Buscar libro**. Al abrir la ventana ya se puede escribir.
- La lista muestra solo los libros que coinciden, mientras se escribe. No importan las tildes ni las mayúsculas, y sirven las abreviaturas que ya entiende el buscador de la Biblia.
- El primer libro que coincide queda elegido, y a la derecha se ven sus capítulos.
- Con un número, como `juan 3`, Enter abre ese capítulo y cierra la ventana.
- Si el libro no tiene ese capítulo, dice cuántos tiene y no abre nada.
- Sin número, Enter abre el capítulo 1 del libro elegido.
- Si nada coincide, lo dice: «No encuentro ese libro.» Enter no hace nada.
- Al borrar el texto vuelve la lista completa.
- Escape cierra la ventana.
- `⌘L` abre esta ventana desde cualquier pestaña y muestra la Biblia. Agregado el 2026-12-29, a petición del equipo.
- `⌘K`, dentro de la ventana, lleva al campo **Buscar libro** y selecciona lo escrito para reemplazarlo. Fuera de ella sigue igual.

### Márgenes

- El contenido tiene 24 píxeles de margen en los cuatro lados, tanto en la lista como en los capítulos. Hoy son 8 y 16.
- Al llegar al final de los capítulos, la última fila se ve entera, con su margen.

## Criterios

- CA-01: al abrir la ventana se puede escribir sin hacer clic.
- CA-02: `exo` y `Éxodo` encuentran el mismo libro.
- CA-03: el primer resultado queda elegido y se ven sus capítulos.
- CA-04: `juan 3` y Enter abre Juan 3 y cierra la ventana.
- CA-05: sin resultados se explica, y Enter no cambia nada.
- CA-06: borrar el texto muestra otra vez los 66 libros.
- CA-07: escribir números o letras no proyecta ni cambia lo que está en vivo.
- CA-08: en el libro con más capítulos, el último se puede ver entero y elegir.
- CA-09: los clics en libros y capítulos funcionan como hoy.
- CA-10: `⌘L` abre la ventana desde cualquier pestaña sin cambiar lo que está en vivo, y no abre dos.
- CA-11: dentro de la ventana, `⌘K` lleva al buscador de libros y no al de la Biblia.

## Límite

Termina cuando se puede encontrar y abrir un capítulo escribiendo dentro de la ventana, con el contenido separado de los bordes.

## Fuera de alcance

- Buscar palabras o versículos en esta ventana. Para eso está el buscador de la Biblia. Desde Mi servicio sí se puede (spec 040).
- Cambiar el lector o el buscador principal.
- Otras ventanas de la app.
