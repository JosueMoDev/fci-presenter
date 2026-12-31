# 040 - Buscar palabras al elegir un pasaje

Estado: **terminada**. Aprobada el 2026-12-31 y probada por el equipo en la app.

Reemplaza, solo para Mi servicio, la regla de la spec 016 que dejaba fuera buscar palabras en esta ventana.

## Problema

En Mi servicio, «Buscar en la Biblia» abre una ventana que solo encuentra libros. Si el operador recuerda la frase pero no la cita, como «El amor de Dios», la ventana responde «No encuentro ese libro.» Tiene que ir a la pestaña Biblia, buscar ahí, recordar la cita y volver.

## Comportamiento

La ventana busca igual que la pestaña Biblia, con las mismas reglas y los mismos resultados.

- El campo dice **Juan 3 16 o palabras**, como en Biblia.
- Desde tres letras, los versículos que contienen lo escrito ocupan el lugar de los capítulos. Primero la frase exacta, sin importar tildes ni mayúsculas, con palabras incompletas, hasta 100 y con el total encontrado.
- Una cita con número, como `jn 3 16`, no busca palabras: muestra los capítulos del libro, como hoy.
- La lista de la izquierda sigue mostrando los libros que coinciden. Si ninguno coincide, muestra los 66. Elegir uno muestra sus capítulos.
- Enter abre la cita o el libro escrito. Si no es ninguno de los dos, abre el resultado marcado, que al inicio es el primero.
- `⌘↓` y `⌘↑` marcan otro resultado, como en Biblia. Entonces Enter abre ese, aunque lo escrito también sea un libro.
- Abrir un resultado muestra su capítulo en la misma ventana, con ese versículo ya elegido. Desde ahí se cambia el rango y se confirma como hoy.
- El botón **Resultados** vuelve a la lista, con la misma búsqueda y el mismo resultado marcado.
- Las versiones están a la vista, como en Biblia. Al abrir está elegida la de la pestaña Biblia. Cambiarla aquí cambia los resultados, el capítulo y la versión del pasaje que se agrega, pero no la pestaña Biblia ni lo que está en vivo.
- Si nada coincide, dice «No encuentro esa cita ni esas palabras.» Enter no hace nada.
- Al borrar el texto vuelven los libros y los capítulos.

La única diferencia con Biblia: los resultados no llevan el botón de proyectar, porque esta ventana sirve para elegir.

## Criterios

- CA-01: `El amor de Dios` muestra los mismos versículos, en el mismo orden, que la pestaña Biblia.
- CA-02: los libros, las abreviaturas y las citas se abren como hoy.
- CA-03: un clic o Enter en un resultado abre su capítulo con el versículo elegido, y se puede confirmar o ampliar el rango.
- CA-04: Resultados vuelve a la misma lista y al mismo resultado.
- CA-05: `hechos` muestra el libro a la izquierda y los versículos con esa palabra a la derecha.
- CA-06: sin coincidencias se explica, y Enter no cambia nada.
- CA-07: buscar, marcar, abrir y cambiar de versión no cambia lo que está en vivo, ni la búsqueda, el capítulo o la versión de la pestaña Biblia.
- CA-08: al escribir rápido, solo se ven los resultados de lo último escrito, y la ventana no se traba.
- CA-09: funciona en Lectura inicial y en Predicación, también con «Cambiar» y con `⌘L`.
- CA-10: todo se hace con el teclado, y el lector dice la cita y el texto de cada resultado.
- CA-11: el pasaje se agrega con la versión elegida en la ventana.
- CA-12: funciona sin internet y en la versión para High Sierra.

## Límite

Termina cuando se puede agregar un pasaje a Mi servicio buscándolo por sus palabras, sin salir de la ventana.

## Fuera de alcance

- La ventana de libros de la pestaña Biblia: ahí el buscador por palabras ya está en la pantalla.
- Elegir varios resultados a la vez.
- Proyectar desde esta ventana.
- Cambiar cómo se ordenan o encuentran los resultados.

## Decisiones técnicas

- Usa la búsqueda que ya existe en `BibleProvider`. No agrega librerías ni cambia la base de datos.
- El texto buscado y la versión viven en la ventana, separados de la pestaña Biblia. Las reglas de búsqueda se comparten, no se copian.
