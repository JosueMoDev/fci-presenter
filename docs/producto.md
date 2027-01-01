# Producto

Qué problema resuelve la app y qué hace cada módulo.

## Por qué existe

Durante un culto, una persona opera la proyección en tiempo real mientras otros cantan o predican. De ahí salen los problemas que esta app resuelve:

| Problema | Respuesta de diseño |
|---|---|
| Quien visita la iglesia no se sabe las canciones | Letra grande y legible desde cualquier asiento |
| Piden una canción y el operador no recuerda el título | Buscar por cualquier frase de la letra |
| La predicación cita un versículo sin aviso | Llegar a cualquier versículo en segundos, solo con el teclado |
| Un error se ve frente a toda la congregación | Abrir o buscar contenido nunca cambia la pantalla; solo cambia al hacer clic en lo que se quiere proyectar |
| No hay presupuesto para servidores | Todo corre y se guarda en el dispositivo |
| No siempre opera la misma persona | Se puede usar sin capacitación técnica |

## Proyección

Es el núcleo. Los demás módulos le entregan contenido y no saben cómo se proyecta.

- El operador ve el contenido completo en su panel: toda la letra de la canción o todo el capítulo de la Biblia.
- Hace clic en una línea de la canción o en un versículo, y solo ese fragmento se proyecta. Nunca se proyectan dos a la vez.
- Puede hacer clic en cualquier fragmento, en cualquier orden y las veces que quiera.
- El fragmento que está en pantalla se distingue claramente dentro del panel.
- Con el teclado puede pasar al fragmento anterior o al siguiente.
- Al escribir el número de una línea, esa línea se proyecta. Si el número puede ser el inicio de otro mayor, espera `Enter`.
- Ocultar el texto dejando el fondo, y limpiar: quitar lo que está en vivo y volver al inicio, sin borrar nada guardado.
- Una o varias pantallas de salida, cada una con su propia ventana. Todas muestran lo mismo, salvo que el operador diga explícitamente a cuál va algo con «Proyectar en…» (spec 029). También pueden variar el tamaño del texto y el degradado sobre la imagen.
- Las pantallas se conectan a la computadora y la app las detecta. Solo se ofrecen las externas: la pantalla integrada de una laptop no se usa para proyectar. No se proyecta por navegador, enlace ni código QR.
- La salida se adapta a cualquier tamaño, resolución, proporción y tasa de refresco.
- La interfaz del operador se adapta a escritorio, tablet y teléfono.

## Cancionero

- Escribir una letra o pegarla en un solo campo de texto.
- Un espacio en blanco (doble Enter) marca dónde empieza la siguiente línea proyectable. Las frases separadas por un solo Enter van juntas y se proyectan juntas:

  ```
  Primera frase
  Segunda frase

  Tercera frase
  ```

  Son dos líneas proyectables: las dos primeras frases juntas, y la tercera.
- No hay tipos de sección. Los coros y las estrofas no tienen un trato especial.
- Cada línea aparece numerada en el panel del operador.
- Organizar por artista y por género dentro del góspel. Una canción puede tener varios artistas, géneros y temas.
- Buscar desde un solo campo por título, artista, género, tema o cualquier fragmento de la letra.
- Si la coincidencia está en la letra, mostrar esa línea y permitir proyectarla directamente.
- Al abrir una canción, sugerir hasta cinco relacionadas por artista, género, tema o una frase de la letra en común. Se pueden abrir o agregar a Mi servicio (spec 035).

## Anuncios

- Se escriben, corrigen y proyectan solo desde el paso Anuncios de Mi servicio. No tienen pestaña (spec 041).
- Un anuncio tiene una o varias líneas, separadas por un espacio en blanco como en las canciones. Se proyecta una a la vez.
- Cada anuncio tiene un botón Proyectar, que pone en vivo su primera línea. Abrirlo no lo proyecta.
- Solo tienen texto. Su primera línea les da nombre en la lista.
- Duran lo que dura el servicio: al finalizarlo se quitan, y vuelven si se recupera. Quitar uno de la lista lo borra. La bienvenida y «Ofrendas y diezmos» están siempre.
- Corregir uno que está en vivo no cambia las pantallas hasta proyectarlo de nuevo.

## Animaciones

- Once animaciones para distintas ocasiones, como confeti, nieve o globos (spec 042).
- Un botón pone o quita la elegida sobre lo que se esté proyectando, sin cambiarlo. No depende del contenido.
- Van sobre el fondo y las fotos, y detrás del texto. Sobre un PDF o un video no se muestran, porque estorbarían.
- Siguen hasta quitarlas o finalizar el servicio. Al abrir la app siempre están apagadas, con la última elegida.

## Biblia

- Versiones guardadas en la app, sin internet ni cuentas.
- Buscar por referencia, con abreviaturas y formatos comunes: `jn 3 16`, `Juan 3:16`, `1 co 13`.
- Buscar por palabras, con la frase exacta primero.
- Reina-Valera es la versión habitual. También NVI, NTV y las demás que estén disponibles.
- Abrir siempre en Génesis 1, en la versión por defecto. Al inicio es la RVR1960 y se cambia en Ajustes.
- Cambiar de versión sin perder el pasaje. Si el versículo en vivo es del capítulo abierto, también cambia en pantalla.
- Al abrir una referencia, mostrar el capítulo completo y ubicarse en el versículo buscado, sin proyectarlo.
- Proyectar un versículo al hacer clic en él. Siempre uno a la vez, nunca varios juntos.
- En pantalla sale el versículo con su cita y su versión: `Juan 3:16 · RVR1960`.
- Agregar un versículo a Mi servicio con doble clic, sin proyectarlo. Los seguidos se juntan: `Génesis 1:1-5 · RVR1960`.

## Fondos y temas

- Degradados y colores sólidos, dibujados por la app. Son la opción predeterminada.
- Imágenes propias como fondo, con un degradado que mantiene legible el texto. La app las guarda en `fci/assets`, dentro de la ubicación elegida en Ajustes.
- Imágenes propias del usuario.
- Un solo tema para toda la proyección: letra, grosor, tamaño máximo, color, alineación y sombra. Se prueba en Ajustes y se proyecta al aplicarlo.
- En cada pantalla se puede ajustar el tamaño del texto, del 70 al 130 %, sin cambiar las demás ni cortarlo.
- Cada canción puede tener su propio fondo: una animación al ritmo que marca el operador, una imagen o varias que cambian, o la animación sobre las imágenes. Si no tiene, usa el general, que vuelve al terminar (specs 050 y 051).
- Si el fondo es una imagen, en cada pantalla se puede bajar su degradado al 75, 50 o 25 %, para que la imagen se vea más.
- Más adelante, temas distintos por módulo o por elemento.

## Mi servicio

- Es la primera pantalla y contiene el itinerario del culto en seis pasos: Bienvenida, Lectura inicial, Alabanza, Predicación, Anuncios y Archivos. Llenarlo es opcional.
- En Mi servicio, el botón de lo que está en vivo pasa a ser Detener, que deja solo el fondo. Si ninguna pantalla está proyectando, pregunta en cuál y la enciende (spec 037).
- Por ahora hay un solo servicio a la vez. Su título lleva la fecha en que se abre la app.
- La bienvenida y «Ofrendas y diezmos» están siempre. El tema y quién predica se proyectan en una tarjeta, con uno de seis diseños. Los puntos se proyectan uno por uno, sumándose o todos juntos (spec 053).
- Quitar una canción no la borra de la biblioteca.
- Finalizar el servicio lo vacía, quita los anuncios y deja solo el fondo, con confirmación. El último finalizado se puede recuperar.
- Si la app se cierra sin finalizar el servicio, al abrirla sigue donde se quedó. Si se finalizó, empieza con la bienvenida en vivo.
- Al cerrar la app con un servicio sin finalizar, pregunta si se finaliza.
- Lo prepara el operador en la misma app: agregar, quitar y reordenar arrastrando dentro de cada paso.
- Hacer clic en un elemento lo abre en el panel. Su botón Proyectar pone en vivo el primer fragmento. Quitar lo que está en vivo deja solo el fondo.
- Sin plantillas ni responsables.
- La lectura y los versículos se buscan por libro, cita o palabras, y en cualquier versión, sin salir de Mi servicio (spec 040).

### Archivos

- En el paso Archivos se arrastran un PDF, fotos o videos a cualquier parte de la ventana, o se eligen con «Agregar archivo». Agregarlos no los proyecta (spec 033).
- Las fotos agregadas juntas forman un grupo, ordenado por nombre. Se pueden mover y quitar, menos la que está en vivo.
- Un grupo de fotos puede pasar solo cada 3, 5 o 10 segundos. Se detiene en la última (spec 036).
- Reproducir pone en vivo la primera página y abre el archivo. Después se avanza como en una canción.
- La página se ve completa, sobre negro, sin texto ni degradado.
- La app guarda su propia copia. La borra cuando ningún servicio la usa, tampoco el último finalizado.
- Un video se controla desde el panel: pausa, adelantar, atrasar, ir a un punto y volumen. Suena una sola vez y al terminar queda solo el fondo. Solo hay uno en vivo a la vez (spec 034).
- Un video que no se puede abrir no se agrega. En la versión para High Sierra se puede convertir, si no está dañado.
- Solo PDF, JPG, PNG, MP4 y MOV. PowerPoint y Keynote se exportan antes a PDF.

## Temporizador y cronómetro

- Una tarjeta del panel izquierdo cuenta hacia atrás o hacia adelante (spec 038). El tiempo se elige en una regla de 1 a 60 minutos, o exacto, de 1 segundo a 23:59:59 (spec 039).
- Los últimos 10 segundos del temporizador se ven en rojo, en las pantallas y en la tarjeta.
- Al llegar a cero suena una chicharra por el sonido de la computadora. Una campana la pone en silencio.
- Iniciar lo pone en vivo en grande, en todas las pantallas o en una sola. Si se proyecta otra cosa sigue contando, y nunca vuelve solo a las pantallas.
- El temporizador se queda en `00:00` hasta que el operador lo quite. Al cerrar la app no se recupera.

## Fechas importantes

Aplazado hasta que la app tenga autenticación, porque son datos de personas (spec 008).

- Al operador le llegará una notificación de cumpleaños, que le permitirá proyectar un mensaje de felicitación con el nombre de la persona.
- Mientras tanto, un cumpleaños se anuncia a mano desde Mi servicio, con la animación que se elija.

## Visión a futuro

No se implementa sin una spec aprobada, pero la arquitectura no debe impedirlo:

- **Seguimiento automático de la letra:** la app escucha el canto y avanza sola. Es la función futura más importante.
- Pedir una canción desde un teléfono.
- Notas para quien predica.
- Videos.

Las finanzas y el inventario de la iglesia quedan para después. Falta decidir si van aquí o en una app aparte. No se implementan ni se preparan en esta etapa.
