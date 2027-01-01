# Accesibilidad

Meta: que una persona pueda operar toda la app solo con el teclado, sin tocar el ratón. Se llega por etapas, y cada etapa tiene su spec.

## Reglas

- Todo lo que se hace con el ratón debe poder hacerse con el teclado.
- Moverse por el panel nunca cambia lo que está en vivo. Solo lo cambian las teclas de proyección.
- En el panel, las flechas, los números y Enter son para proyectar. Los comandos con `⌘` y `⌥` son para moverse y abrir cosas, con dos excepciones: `⌘⌫` limpia y `⌥⌫` oculta el texto.
- Al escribir en un campo, las teclas escriben. Un comando no debe quitarle a la persona una forma habitual de editar texto.
- Con una ventana abierta, los comandos del panel que está detrás no responden.
- El control con foco se ve con un solo borde, `FocusRing`, que cubre toda la app. Un control nuevo no dibuja el suyo.
- Un comando nuevo no repite uno de la app ni uno de su menú, y se agrega a la tabla de este documento.
- Donde quepa, el comando se muestra junto a su botón o campo.
- En Windows y Linux, `Ctrl` reemplaza a `⌘` y `Alt` a `⌥`.

## Teclas de hoy

| Tecla | Qué hace | Dónde |
|---|---|---|
| `↓` `→` | Proyecta la línea o el versículo siguiente. En un capítulo recién abierto, empieza desde el versículo marcado | Todo el panel |
| `↑` `←` | Proyecta el anterior | Todo el panel |
| `←` y `→` | Cambian los minutos del temporizador, con el foco en su regla | Todo el panel |
| Flechas y números | `↓` y `↑` giran la rueda con foco, `←` y `→` pasan a otra, y un número la pone en ese valor | Ventana Tiempo exacto |
| Espacio | Pausa o sigue el video en vivo, o las imágenes y los nombres de las visitas que pasan solos, si ningún botón tiene el foco | Todo el panel |
| `←` `→` | Con un video en vivo, atrasa o adelanta 10 segundos | Todo el panel |
| Números y Enter | Proyecta esa línea, ese versículo o esa página | Con un contenido abierto a la vista |
| `⌥⌫` | Quita o devuelve el texto y deja el fondo | Todo el panel |
| `⌘⌫` | Limpia: quita lo que está en vivo. En un campo con texto, lo borra | Todo el panel |
| `⌘←` `⌘→` | Pasa a la pestaña anterior o siguiente. En un campo con texto, mueve el cursor | Todo el panel |
| `⌥←` `⌥→` | Pasa a la versión anterior o siguiente. En un campo con texto, salta de palabra | Biblia |
| `⌘K` | Va al buscador. En Mi servicio, al primer campo del paso; en Archivos, a «Agregar archivo» | Todo el panel, menos Ajustes, y la ventana de libros |
| `⌘↓` `⌘↑` | Marca la fila o el elemento siguiente o anterior, sin proyectar | Música, resultados de la Biblia y Mi servicio |
| Enter | Abre lo marcado, igual que un clic | Listas y Mi servicio |
| `⌥Enter` | Proyecta lo marcado, igual que su botón. En Mi servicio, si ya está en vivo, lo detiene. Un archivo, además, se abre | Música y Mi servicio |
| `⌘Enter` | Agrega lo marcado a Mi servicio | Música |
| `⌫` | Borra o quita lo marcado. Pregunta antes de borrar, y de quitar algo que está en vivo | Música y Mi servicio |
| `↓` `↑` | Pasa de un resultado a otro sin salir del buscador | Buscadores de las listas y de Alabanza |
| `⌘P` | Elige en qué pantalla proyectar lo marcado, con dos o más proyectando | Mi servicio |
| `⌘N` | Escribe una canción nueva | Música |
| `⌥→` `⌥←` | Pasa al paso siguiente o anterior | Mi servicio |
| `⌥↓` `⌥↑` | Mueve la fila marcada dentro de su paso | Mi servicio |
| `⌘S` | Guarda | Formularios de canción y anuncio |
| `F1` | Abre la ayuda, que también está en el botón «?» | Todo el panel |
| `⌘L` | Abre los libros de la Biblia. En Lectura inicial y Predicación, el buscador de Mi servicio | Todo el panel |
| `⌘↓` `⌘↑` | Mueve el foco por los versículos, sin proyectar. Con un rango de Mi servicio, la primera vez solo lo suelta | Con un capítulo a la vista |
| Enter | Proyecta el versículo con foco | Con un capítulo a la vista |
| `⌘Enter` | Agrega el versículo con foco a Mi servicio | Con un capítulo a la vista |
| `↓` `↑` | Pasa al libro siguiente o anterior | Ventana de libros |
| `⌥` y flechas | Se mueve por los capítulos | Ventana de libros |
| Enter | Abre el capítulo marcado | Ventana de libros |
| `⌘↓` `⌘↑` y Enter | Marcan un versículo encontrado y lo abren. Si lo escrito no es un libro, también `↓` y `↑` | Resultados del buscador de Mi servicio |
| Flechas, Enter y `⌘Enter` | Recorren los versículos, eligen uno o un rango, y lo confirman | Versículos del buscador de Mi servicio |
| `Tab` `⇧Tab` | Pasa al control siguiente o anterior: pestañas, contenido y panel izquierdo. Se salta las líneas, los versículos y las filas, que tienen sus teclas | Toda la app |
| `⇧` y flechas | Va al control más cercano en esa dirección, sin proyectar. En un campo con texto, selecciona | Toda la app |
| Enter y Espacio | Activan el control con foco, una vez por pulsación. Con un número a medio escribir, Enter es para el número | Toda la app |
| Escape | Quita el foco del control, sale del campo, cancela el número escrito, quita la marca o el foco, vuelve a la lista o cierra la ventana. En un formulario con cambios, pregunta | Según el caso |

En la ventana de puntos, Enter crea un renglón, `Tab` lo hace subpunto, `⇧Tab` lo devuelve a punto, y `⌘B` y `⌘I` ponen negrita y cursiva. Escape sale del texto hacia Cancelar y no cierra la ventana (spec 053).

En la ventana Animaciones, las flechas eligen una y Enter la pone. El lector dice cuál es y si está encendida (spec 042).

## Etapas

| Etapa | Qué permite | Estado |
|---|---|---|
| 1. Pestañas | Cambiar de pestaña con `⌘←` y `⌘→` | Terminada, spec 017 |
| 2. Biblia | Elegir libro y capítulo, recorrer los versículos, proyectarlos y agregarlos a Mi servicio | Terminada, specs 018 y 019 |
| 3. Listas | Recorrer canciones y resultados, abrirlos y volver | Terminada, spec 028 |
| 4. Mi servicio | Agregar, abrir, reordenar y quitar | Terminada, spec 028 |
| 5. Botones y formularios | Llegar a cada botón con Tab, ver siempre dónde se está y activarlo con Enter o Espacio | Terminada, specs 031 y 032 |
| 6. Ayuda | Una ventana con todos los comandos | Terminada, spec 028 |
| 7. Lector de pantalla y contraste | Nombres para VoiceOver y contraste suficiente en ambos temas | Pendiente |

El orden puede cambiar. Cada etapa se define y se aprueba en su propia spec.
