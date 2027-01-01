# Interfaz del operador

Al abrir la app, la llama se llena de morado mientras cargan la sesión, el servicio y la Biblia. Después aparece el panel, en Mi servicio (specs 006 y 026).

Distribución en escritorio:

| Zona | Contenido |
|---|---|
| Arriba | Pestañas Música, Biblia, Mi servicio (con su número de elementos) y Ajustes |
| Izquierda | Una tarjeta por pantalla conectada, qué está en vivo, Limpiar, Solo fondo, Anterior y Siguiente, y el fondo de proyección: un color o una imagen, que se elige en un modal. A su lado, el botón de la animación. Debajo, el temporizador y cronómetro; con poca altura, en una sola fila. Siempre visible |
| Derecha | Contenido de la pestaña elegida |

El panel parte de 560 de ancho y el contenido de 620; lo que sobra se reparte en partes iguales.

Tarjetas de pantalla (spec 027):

- Muestran lo que proyecta la pantalla, su nombre, estado, resolución y conexión, y sus botones de proyectar, tamaño del texto y, si el fondo es una imagen, degradado.
- Van de 2 a 4 por fila, según el ancho. La vista previa se achica para que la tarjeta quepa con sus botones, y si hay una sola va a su izquierda. Si no caben todas, se desplazan solo las tarjetas, con la barra a la vista; los controles quedan siempre a la vista.
- Apagada, su vista previa se oscurece. Sin pantallas conectadas, un recuadro explica cómo conectar una.

Con un video en vivo, entre las tarjetas y los controles aparece el reproductor: el video, sus botones, el tiempo que lleva y el que falta. Sigue a la vista en todas las pestañas (spec 034).

Contenido de cada pestaña:

- **Música:** la lista con su buscador (`⌘K`): el nombre de cada canción y su artista. Al abrir un elemento, sus líneas numeradas ocupan el lugar de la lista. Debajo de una canción van las relacionadas, y cada una dice qué comparte (spec 035).
- **Biblia:** el buscador (`⌘K`), los libros (`⌘L`, desde cualquier pestaña) y el capítulo como texto corrido. Al buscar palabras, los resultados ocupan el lugar del capítulo.
- **Buscador de Mi servicio:** encuentra libros, citas y palabras con las mismas reglas que Biblia, y tiene sus propias versiones. Los resultados ocupan el lugar de los capítulos (spec 040).
- **Mi servicio:** un stepper de seis pasos, con el título del servicio, finalizar y recuperar arriba, y Atrás y Siguiente abajo. Solo se desplaza el contenido del paso. Con dos o más pantallas proyectando, cada elemento tiene también «Proyectar en…»; la tarjeta de una pantalla con algo aparte lo dice y permite volver a lo general (spec 029).
- **Predicación:** arriba, Tema y Predica, con la tarjeta al lado; abajo, Puntos y Versículos. Predica une el trato, que se elige, y el nombre (spec 053).
- **Puntos de la predicación:** es una ventana de 1120. Cada renglón es un punto o un subpunto, con negrita, cursiva y resaltado, y se puede pegar una lista entera. Al lado va la vista previa y las tres formas de proyectar. Nada llega a la pantalla hasta Guardar. En el paso, cada fila solo proyecta; un clic la abre en la ventana (spec 053).
- **Diseño de la tarjeta:** es una ventana de 1160 con los seis diseños y los datos reales. Cambia la pantalla solo con «Usar este» (spec 053).
- **Bienvenidas y listas:** fila fija del paso Anuncios, debajo de las ofrendas. Un clic la abre para escribir el mensaje y los textos, como los nombres de las visitas, y elegir si pasan en Automático o Manual. Sin textos no se puede proyectar (spec 047).
- **Animaciones:** es una ventana, no una pestaña. El botón tiene dos partes: el nombre pone o quita la animación, y la flecha abre la ventana, con una muestra en movimiento de cada una. Elegir no proyecta; Poner sí. Encendido, el botón es morado (spec 042).
- **Imágenes de fondo:** es una ventana. Un clic usa una imagen. Con «Elegir varias» se marcan dos o más y se elige cuándo cambian: por tiempo o con cada canción. El panel dice cuántas son (spec 043).
- **Fondo de la canción:** es una ventana. La abre el botón Fondos, junto a Editar en una canción abierta, y también se abre al guardar una canción nueva. Un selector elige Animación, Media o Ninguno, y cada opción muestra solo lo suyo: Barras, Onda, Círculo y Espejo con Ritmo y Tranquilo, y lo que va Detrás (spec 051), las imágenes de la carpeta, o el fondo general. Nada cambia hasta Guardar (spec 050).
- **Importar canciones:** botón de la pestaña Música, junto a Nueva canción. Abre un archivo y muestra un resumen antes de guardar (spec 044).
- **Ventanas de confirmar y de elegir:** todas usan `QuestionDialog`: el mismo ancho, un icono con el título, el contenido y los botones abajo, separados por una línea. Solo son más anchas las que llevan muestras: Animaciones, los puntos y el diseño de la tarjeta, que no llevan icono, y el tamaño del texto y el degradado, con las medidas de la spec 023. Al confirmar, el mensaje va en un recuadro, y Cancelar va primero y tiene el foco.
- **Ajustes:** el tema de proyección, con un ejemplo, la versión de la Biblia por defecto, la apariencia del panel y la carpeta de recursos, en dos columnas y sin desplazarse. En ventanas angostas, en una. Cada opción lleva una muestra de cómo se ve. Nada cambia ni se guarda hasta pulsar Aplicar. Mover la carpeta pide confirmar y bloquea el panel con la llama.

Reglas:

- Un clic proyecta. En la Biblia, un doble clic agrega el versículo a Mi servicio; por eso el clic espera un cuarto de segundo. Lo que está en vivo queda resaltado; si es un rango, completo, y las flechas no salen de él hasta hacer clic en otro versículo.
- Cada pestaña recuerda lo que tenía abierto. `Volver`, o un clic en la pestaña elegida, regresa a su lista.
- Los números del teclado solo proyectan el contenido que está a la vista.
- Cambiar de pestaña no cambia lo que está en vivo.
- La marca del teclado es un borde del color del texto, distinto del morado y del verde de lo que está en vivo. Marcar nunca proyecta (spec 028).
- En la pantalla del operador, el botón de proyectar dice «Ventana pequeña».
- El capítulo de la Biblia se lee como un libro: letra con serifa, título grande y números pequeños. Las versiones están en una franja fija encima del capítulo y nunca tapan el texto.
- El color de acento es morado.
- Apariencia clara en tonos crema y oscura, o la del sistema, que es la opción por defecto. Nunca cambia lo que se proyecta.
- En un grupo de opciones, la elegida lleva borde morado y fondo morado suave.
- Los botones con texto miden 38 de alto en toda la app, también en las ventanas. Son más altos los de Letra y Grosor, en Ajustes, y los de Mi servicio, su buscador y las tarjetas de pantalla, de 44. Las flechas de una pantalla aparte son más discretas, de 30.
- Superficies planas, esquinas redondeadas y un solo color de acento. El verde solo indica lo que se está proyectando: una pantalla, o una fila de Mi servicio. Las ofrendas y los demás anuncios tienen un color propio en su ícono. El borde del control con foco es ámbar, para no confundirse con ninguno.
- La letra de la interfaz es Inter.
- Los widgets toman los colores de `context.palette`, nunca directamente de `AppColors`.
- Colores, íconos e identidad propios. Los íconos son de línea fina y están en `line_icons.dart`.
- Las acciones destructivas van separadas de las frecuentes y piden confirmación.
- En ventanas angostas el panel va arriba y el contenido abajo. El diseño para tablet y teléfono está pendiente.
- La interfaz está en español.
