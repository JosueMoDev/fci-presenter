# Proyección

Es la decisión central del sistema.

## Contrato

No hay diapositivas. Hay un contenido abierto, que solo ve el operador, y un fragmento en vivo, que ve la congregación.

```
Song | BibleChapter | Announcement | ServiceFile
              |
              v
   ProjectableContent          completo, en el panel del operador
              |
              |  clic en un fragmento
              v
           Fragment            uno solo, en las pantallas
```

| Contenido | Fragmento que se proyecta |
|---|---|
| Canción | Una línea, según los espacios en blanco de la letra |
| Capítulo de la Biblia | Un versículo |
| Anuncio | Una línea, igual que en las canciones |
| PDF o grupo de fotos | Una página o una imagen |
| Puntos de la predicación | Un punto con su número y sus subpuntos, los que van hasta ese, o todos, según la forma elegida (spec 053) |
| Bienvenidas y listas | El mensaje y los nombres en grande, de uno en uno o hasta tres; al final, solo el mensaje. Pasan solos cada 3 segundos, o a mano |
| Video | El video completo |

- `ProjectableContent`: origen, título y lista de fragmentos en su orden natural.
- `Fragment`: identificador, texto, cita opcional (`Salmos 1:2`) y atribución opcional. Si lleva `Picture` (archivo y página), se dibuja esa imagen y no el texto. Si lleva `video`, se muestra ese archivo.
- `ProjectionState`: fragmento en vivo, contenido al que pertenece, modo (`normal`, `black`, `textHidden`).
- El contenido abierto en el panel no forma parte de `ProjectionState`. Se puede abrir otra canción mientras sigue en vivo una línea de la anterior.

Agregar un módulo significa exponer su contenido como `ProjectableContent`. El motor no cambia.

## Comandos

El estado solo cambia con comandos:

| Comando | Efecto |
|---|---|
| `Project` | Pone en vivo el fragmento indicado. Es lo que produce un clic |
| `Replace` | Cambia el contenido en vivo sin cambiar el modo. Lo usa la Biblia al cambiar de versión |
| `Next`, `Previous` | Pone en vivo el fragmento vecino, dentro del contenido que está en vivo |
| `SetMode` | Cambia entre normal, negro y texto oculto. El panel ya no ofrece el negro (spec 020) |
| `Clear` | Quita lo que está en vivo y vuelve al modo normal. Queda solo el fondo |

- Cada comando lleva su origen: `operator` y, en el futuro, `lyricFollower` o `remote`.
- El operador siempre tiene prioridad sobre los demás orígenes.
- El motor es una función pura: `(estado, comando) → estado`. Se prueba sin interfaz.

El seguimiento automático de la letra será otro emisor de `Project`. No necesitará cambios en el motor ni en las salidas.

## Salidas

- Una salida puede tener su propio contenido, aparte de lo general. Los comandos de siempre no la tocan. Vuelve a lo general cuando el operador lo pide o al apagarla, y no se guarda en la sesión (spec 029).
- Cerrar la app con salidas abiertas pide confirmar. El botón de cerrar y `Cmd+Q` siguen el mismo camino. Minimizar o agrandar la ventana principal no cambia las salidas.
- Solo dibujan `ProjectionState`, con el fondo y el tema elegidos. No consultan datos ni toman decisiones.
- `ProjectionState` es serializable, para poder cambiar el plugin de ventanas por uno que use procesos o motores separados.
- Cada salida calcula su composición con el tamaño real de su pantalla: el texto más grande que quepa, sin cortarse, dentro de un margen seguro configurable y sin pasar de un tamaño máximo por renglón.
- A ese tamaño se le aplica el porcentaje de su pantalla, de 70 a 130 %, igual al texto y a su cita. Si lo agranda, solo hasta donde quepa.
- Entre el texto y su cita hay un espacio del 3 % de la altura de la pantalla.
- Sobre una imagen, y solo mientras hay texto, va un degradado. Su valor inicial, 100 %, mantiene el contraste en 4,5 a 1 o más. El operador puede bajarlo en cada pantalla hasta el 25 %, y entonces el contraste depende de la imagen.
- Fondo y texto son capas independientes. Cambiar de fragmento no redibuja el fondo.
- La animación es una capa aparte, como el fondo: no forma parte de `ProjectionState`. Va encima del fondo, las fotos y el degradado, y detrás del texto, que mientras tanto lleva sombra para leerse sobre piezas claras. No se dibuja sobre un PDF o un video, ni en una salida aparte. Cambiar de línea no la reinicia, y apagada no consume nada (spec 042).
- Cada animación vive en su propio archivo, en `output/animations/`, y se registra en `animation_style.dart`.
- Una página o imagen se dibuja al tamaño de la pantalla más grande, con límite 4K. Si todavía no está lista, o no se puede abrir, la salida se queda con lo que mostraba.
- `SlideshowNotifier` pasa solas las imágenes de un grupo con tiempo elegido. Prepara la siguiente antes de proyectarla, y al recuperar la sesión empieza en pausa.
- Un punto lleva un `PointsSlide` con lo que se dibuja: tema, números, formato y cuáles van atenuados. Al guardar los puntos, el que está en vivo se cambia por su versión nueva; si se borró, sigue hasta pasar a otro. `livePointsFollowerProvider` mantiene al día los demás (spec 053).
- La tarjeta de la predicación lleva su `CardDesign`. Los seis se describen en `card_style.dart` y los dibuja un solo componente, `OutputCard`, con medidas en porcentaje del ancho de una pantalla de 16:9 (spec 053).
- `BackgroundGroupNotifier` cambia solo el fondo entre varias imágenes, por tiempo o con cada canción. Espera mientras un archivo cubre la pantalla, y prepara la imagen antes de mostrarla. En las salidas el cambio es un fundido; en el panel, inmediato. El grupo se guarda en la sesión, por nombre de archivo (spec 043).
- `SongBackgroundsNotifier` tiene el fondo de cada canción, y `songRotationProvider` cambia sus imágenes, una rotación por canción y solo mientras está en vivo. `shownBackgroundProvider` decide qué fondo lleva cada salida: el de la canción que muestra, o el general (spec 050).
- `ServiceClockNotifier` lleva el temporizador y el cronómetro. Cada segundo cambia el texto con `Replace`, solo donde ya está en vivo. La cuenta sale de la hora de la computadora. No se guarda en la sesión.
- Las animaciones de las canciones se dibujan con código, detrás del texto, con una sombra suave solo alrededor de la letra que mantiene el contraste de 4,5 a 1. El compás es un `Tempo` con hora de inicio: cada salida calcula su posición con el reloj de la computadora, y por eso todas van juntas. Se detienen cuando algo cubre la pantalla o si el sistema pide reducir el movimiento. Cada una es un `MotionScene` en su propio archivo (specs 045 y 050). Sobre una imagen, el orden es imagen, degradado, animación y letra (spec 051).
- El video en vivo lo maneja `VideoNotifier`: empieza al proyectarse, se pausa con «Solo fondo» y se libera al cambiar lo que está en vivo. Al terminar limpia las salidas que lo mostraban. No se recupera con la sesión.
- En Mac un solo reproductor alimenta todas las ventanas. En Electron, cada salida tiene el suyo, sin sonido, y sigue la posición que manda el panel (ADR 0004).
- Si se desconecta una pantalla, las demás continúan. Si regresa, recupera lo que está en vivo.
- Si la ventana del operador se cierra, se cierran las salidas y la app termina. Al arrancar se cierra cualquier salida que haya quedado de antes, y ninguna se abre sola.
- Abrir o cerrar una salida tiene un límite de 5 segundos. Una salida que no responde no bloquea a las demás.
- Con una sola pantalla, la salida nunca tapa el panel del operador.

## Rendimiento y confiabilidad

Son requisitos con prueba, no recomendaciones.

| Requisito | Meta |
|---|---|
| Del clic al fragmento en pantalla | Menos de 100 ms |
| Resultados de búsqueda local | Menos de 150 ms con 5 000 canciones |
| Memoria en una sesión de 3 horas | Se estabiliza; no crece de forma continua |

- En Electron, cada cuadro redibuja la ventana entera. Por eso las animaciones se mueven en la salida y se ven quietas en el panel. **Ventana > Diagnóstico de gráficos** dice si la tarjeta gráfica está en uso y a cuántos cuadros por segundo va cada salida.
- Los degradados se dibujan por código. No se guardan como imagen.
- Se guarda la imagen original y se carga en memoria reducida al tamaño de una pantalla 4K. Se prepara antes de mostrarse.
- Solo permanecen en memoria el fondo actual y el siguiente, la imagen de las canciones si se eligió, hasta seis páginas de archivos y tres PDF abiertos. La página siguiente y la anterior se preparan antes de pedirlas.
- Importar, leer Biblias, indexar y migrar se hace fuera del hilo de la interfaz.
- Todo controlador, suscripción, timer, imagen o ventana se libera al cerrarse.
- Una imagen dañada o una falla de red no cambia lo que está en vivo.
- La sesión se guarda en cada cambio y se recupera al abrir la app, menos el tiempo y el video.
