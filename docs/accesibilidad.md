# Accesibilidad

Meta: que una persona pueda operar toda la app solo con el teclado, sin tocar el ratón. Se llega por etapas, y cada etapa tiene su spec.

## Reglas

- Todo lo que se hace con el ratón debe poder hacerse con el teclado.
- Moverse por el panel nunca cambia lo que está en vivo. Solo lo cambian las teclas de proyección.
- En el panel, las flechas, los números y Enter son para proyectar. Los comandos con `⌘` y `⌥` son para moverse y abrir cosas, con dos excepciones: `⌘⌫` limpia y `⌥⌫` oculta el texto.
- Al escribir en un campo, las teclas escriben. Un comando no debe quitarle a la persona una forma habitual de editar texto.
- Con una ventana abierta, los comandos del panel que está detrás no responden.
- Un comando nuevo no repite uno de la app ni uno de su menú, y se agrega a la tabla de este documento.
- Donde quepa, el comando se muestra junto a su botón o campo.
- En Windows y Linux, `Ctrl` reemplaza a `⌘` y `Alt` a `⌥`.

## Teclas de hoy

| Tecla | Qué hace | Dónde |
|---|---|---|
| `↓` `→` | Proyecta la línea o el versículo siguiente. En un capítulo recién abierto, empieza desde el versículo marcado | Todo el panel |
| `↑` `←` | Proyecta el anterior | Todo el panel |
| Números y Enter | Proyecta esa línea o ese versículo | Con un contenido abierto a la vista |
| `⌥⌫` | Quita o devuelve el texto y deja el fondo | Todo el panel |
| `⌘⌫` | Limpia: quita lo que está en vivo. En un campo con texto, lo borra | Todo el panel |
| `⌘←` `⌘→` | Pasa a la pestaña anterior o siguiente. En un campo con texto, mueve el cursor | Todo el panel |
| `⌥←` `⌥→` | Pasa a la versión anterior o siguiente. En un campo con texto, salta de palabra | Biblia |
| `⌘K` | Va al buscador | Música, Biblia, Anuncios y la ventana de libros |
| `⌘L` | Abre los libros de la Biblia. En Lectura inicial y Predicación, el buscador de Mi servicio | Todo el panel |
| `⌘↓` `⌘↑` | Mueve el foco por los versículos, sin proyectar. Con un rango de Mi servicio, la primera vez solo lo suelta | Con un capítulo a la vista |
| Enter | Proyecta el versículo con foco | Con un capítulo a la vista |
| `⌘Enter` | Agrega el versículo con foco a Mi servicio | Con un capítulo a la vista |
| `↓` `↑` | Pasa al libro siguiente o anterior | Ventana de libros |
| `⌥` y flechas | Se mueve por los capítulos | Ventana de libros |
| Enter | Abre el capítulo marcado | Ventana de libros |
| Flechas, Enter y `⌘Enter` | Recorren los versículos, eligen uno o un rango, y lo confirman | Versículos del buscador de Mi servicio |
| Escape | Sale del buscador, cancela el número escrito, quita el foco o cierra la ventana | Según el caso |

## Etapas

| Etapa | Qué permite | Estado |
|---|---|---|
| 1. Pestañas | Cambiar de pestaña con `⌘←` y `⌘→` | Terminada, spec 017 |
| 2. Biblia | Elegir libro y capítulo, recorrer los versículos, proyectarlos y agregarlos a Mi servicio | Terminada, specs 018 y 019 |
| 3. Listas | Recorrer canciones, anuncios y resultados, abrirlos y volver | Pendiente |
| 4. Mi servicio | Agregar, abrir, reordenar y quitar | Pendiente |
| 5. Botones y formularios | Llegar a cada botón con Tab, ver siempre dónde se está y activarlo con Enter o Espacio | Pendiente |
| 6. Ayuda | Una ventana con todos los comandos | Pendiente |
| 7. Lector de pantalla y contraste | Nombres para VoiceOver y contraste suficiente en ambos temas | Pendiente |

El orden puede cambiar. Cada etapa se define y se aprueba en su propia spec.
