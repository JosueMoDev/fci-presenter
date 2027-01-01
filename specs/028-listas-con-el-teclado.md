# 028 - Listas y Mi servicio con el teclado

Estado: **terminada el 2026-12-30**. Probada en la app real. Falta Intel, en la prueba general del MVP

Etapas 3, 4 y 6 de `docs/accesibilidad.md`: listas, Mi servicio y ayuda.

## Problema

- `⌘K` permite buscar una canción, pero para abrir el resultado hace falta el ratón. Cuando piden una sin aviso, ese paso cuesta segundos.
- Mi servicio es la primera pantalla y casi todo en ella depende del ratón.
- Los formularios no se guardan ni se cancelan con el teclado.
- Nada en la app dice qué teclas existen.

## Comportamiento

Las teclas hacen lo mismo en todas las listas, y son las que ya usa la Biblia:

| Tecla | En una lista |
|---|---|
| `⌘↓` `⌘↑` | Marca la fila siguiente o anterior |
| Enter | Lo mismo que un clic en la fila marcada |
| `⌥Enter` | Lo mismo que su botón Proyectar |
| `⌘Enter` | La agrega a Mi servicio |
| `⌫` | La borra o la quita |
| Escape | Quita la marca |

### La marca

- Es un borde alrededor de la fila. Se distingue de la que está en vivo, y una fila puede tener las dos.
- Marcar nunca proyecta. Se detiene en los extremos, avanza con la tecla presionada y la fila siempre queda a la vista.
- Sin marca, `⌘↓` empieza en la primera fila y `⌘↑` en la última.
- Un clic en otra parte o cambiar de pestaña la quita.
- Las flechas sin `⌘` siguen moviendo lo que está en vivo, también con una fila marcada.
- Con un número a medio escribir, Enter y Escape son para el número, como hoy.

### Música y Anuncios

- En el buscador, `↓` y `↑` también mueven la marca, sin salir del campo. Al escribir queda marcado el primer resultado.
- `⌘K`, una frase y Enter abren la canción. Con `⌥Enter`, se proyecta la línea encontrada.
- `⌘Enter` avisa que se agregó, como en la Biblia.
- `⌫` pide la confirmación de siempre. En el buscador solo borra texto.
- `⌘N` abre Nueva canción o Nuevo anuncio.
- Con una canción o un anuncio abierto, Escape vuelve a la lista, con esa fila marcada y la búsqueda como estaba. Sus líneas se proyectan con los números, como hoy.
- Al buscar palabras en la Biblia, los resultados se recorren igual. Enter abre el marcado; `⌥Enter`, `⌘Enter` y `⌫` no actúan ahí.

### Mi servicio con el teclado

| Tecla | Qué hace |
|---|---|
| `⌥→` `⌥←` | Pasa al paso siguiente o anterior |
| `⌘↓` `⌘↑` | Marca el elemento siguiente o anterior del paso, sin proyectar |
| `⌥Enter` | Lo mismo que el botón Proyectar del elemento marcado |
| Enter | Abre el elemento marcado, igual que un clic |
| `⌥↓` `⌥↑` | Mueve la fila marcada dentro de su paso |
| `⌫` | Quita la fila marcada |
| `⌘K` | Va al primer campo del paso. En Lectura inicial, abre el buscador de la Biblia |
| Escape | Sale del campo, quita la marca o vuelve al paso si hay un elemento abierto |

- Se marca todo lo que tiene botón Proyectar en el paso: la bienvenida, la lectura, la tarjeta y cada fila.
- La marca es un borde que se distingue del de «En vivo». Un elemento puede tener los dos. Siempre queda a la vista y se detiene en los extremos.
- Sin marca, `⌘↓` empieza en el primero y `⌘↑` en el último. Cambiar de paso la quita.
- Las flechas sin tecla adicional siguen moviendo solo lo que está en vivo.
- `⌥Enter` no hace nada si no hay un elemento marcado.
- Al mover una fila, la marca va con ella. Al quitarla, pasa a la siguiente, o a la anterior si era la última.
- `⌫` pregunta antes si la fila está en vivo, porque la pantalla queda solo con el fondo. Las filas fijas no se quitan.
- En Alabanza, `↓` y `↑` recorren los resultados sin salir del campo y Enter agrega el marcado. El primero queda marcado al escribir. El campo queda listo para otra canción.
- Escape no borra lo escrito, salvo la búsqueda de Alabanza. En un capítulo con un versículo con foco, el primer Escape quita el foco.
- En un campo con texto, las teclas de editar no cambian: `⌘↓`, `⌘↑`, `⌥←`, `⌥→` y `⌫` son del campo.
- Con un número a medio escribir, Enter y Escape son para el número. Si el foco está en un botón, Enter y Espacio son para ese botón.
- Con una ventana abierta, ninguna de estas teclas actúa.

### Formularios de canción y anuncio

- `⌘S` guarda, igual que Guardar.
- Escape hace lo mismo que Cancelar: con cambios sin guardar, pregunta. Otro Escape sigue editando; nunca descarta.

### Ayuda

- `F1` abre una ventana con todas las teclas, agrupadas por pantalla. También un botón «?» al final de las pestañas.
- Muestra primero las de la pantalla en que se está. Escape la cierra.
- En Windows y Linux muestra `Ctrl` y `Alt`.

### Convivencia con lo demás

- Con una ventana abierta, ninguna tecla del panel responde.
- En un campo con texto, las teclas de editar no cambian: `⌘↓`, `⌘↑`, `⌥←`, `⌥→` y `⌫` son del campo.
- Si el foco está en un botón, Enter y Espacio son para ese botón.
- Los clics y las teclas de hoy funcionan igual.

## Criterios

### Listas

- CA-01: `⌘↓` y `⌘↑` recorren canciones, anuncios y resultados de la Biblia, se detienen en los extremos y mantienen la fila a la vista.
- CA-02: marcar, abrir, agregar o borrar no cambia lo que está en vivo.
- CA-03: con una fila marcada, las flechas sin `⌘` mueven lo que está en vivo.
- CA-04: al buscar queda marcado el primer resultado, `↓` pasa al segundo sin salir del campo y Enter lo abre.
- CA-05: `⌥Enter` proyecta la línea encontrada por la letra o, si no la hay, la primera.
- CA-06: `⌘Enter` agrega a Mi servicio y avisa, sin proyectar.
- CA-07: `⌫` pide confirmación para borrar, y en el buscador solo borra texto.
- CA-08: `⌘N` abre el formulario de su pestaña y no hace nada en las demás.
- CA-09: Escape vuelve a la lista con la búsqueda y la fila marcada.
- CA-10: la marca y lo que está en vivo se distinguen, en el tema claro y en el oscuro.

### Lo demás

- CA-11: `⌘S` guarda y Escape cancela. Con cambios, ningún número de Escapes los descarta.
- CA-12: `F1` y «?» abren la ayuda, con las teclas de la pantalla actual primero.
- CA-13: con una ventana abierta, ninguna tecla de esta spec actúa en el panel.
- CA-14: con un número a medio escribir, Enter y Escape son para el número.
- CA-15: en un campo con texto, las teclas de editar funcionan como siempre.

### Mi servicio

- CA-16: `⌥→` y `⌥←` recorren los cinco pasos sin cambiar lo que está en vivo ni lo escrito.
- CA-17: `⌘↓` y `⌥Enter` proyectan cualquier elemento de los cinco pasos, como su botón.
- CA-18: marcar no proyecta, y las flechas solas mueven lo que está en vivo.
- CA-19: `⌥↓` y `⌥↑` cambian el orden, la marca sigue a la fila y el orden se conserva al reabrir.
- CA-20: `⌫` quita la fila; si está en vivo pregunta, y cancelar no cambia nada. Las fijas no se quitan.
- CA-21: se agregan dos canciones seguidas en Alabanza sin ratón.
- CA-22: `⌘K` lleva al primer campo de cada paso, y en Lectura inicial abre el buscador.
- CA-23: Escape sale de un campo sin perder lo escrito y vuelve de un elemento abierto a su paso.
- CA-24: al escribir en un campo con texto, con una ventana abierta o con un número a medio escribir, estas teclas no actúan.
- CA-25: la marca y «En vivo» se distinguen en el tema claro y en el oscuro.

## Límite

Termina cuando se busca, abre, proyecta y agrega una canción, y se arma y se recorre un culto en Mi servicio, sin ratón.

## Fuera de alcance

- Llegar con Tab a los demás botones, como editar o duplicar, y la pestaña Ajustes: etapa 5.
- VoiceOver y contraste: etapa 7.
- Marcar líneas dentro de una canción abierta: ya se llega a todas con los números.
- Cambiar las teclas en Ajustes.
- Los detalles visuales de las ventanas, que van en su propia spec.

## Decisiones técnicas

- Una sola pieza en `presenter` lleva la marca. Cada lista le dice sus filas y qué hace cada tecla.
- La ayuda y sus grupos salen de una sola tabla en el código. `docs/accesibilidad.md` se actualiza con las mismas teclas.
- Sin cambios en `core`, en la base de datos ni en las dependencias.

## Tests que cambian

Ninguno previsto. Si al implementar alguno choca, se consulta antes de tocarlo.

## Decidido

- La ayuda se abre con `F1` y con el botón «?». En una laptop Mac, `F1` puede pedir `fn`; por eso el botón siempre está. Se evitó `⌘?` porque su lugar cambia según el teclado.
