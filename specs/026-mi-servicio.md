# 026 - Mi servicio

Estado: **terminada, probada en la app real el 2026-12-30**

La spec 041 quita los tipos de anuncio (RF-7) y la 042 reemplaza las animaciones (RF-10).

El diseño y los requisitos son de Jonás. Cambia reglas de las specs 004 (Mi servicio, finalizar) y 025 (pregunta al cerrar), y agrega el arranque a la 006.

## Problema

Quien opera la app arma el culto en varias pantallas. Quiere configurar todo el itinerario en una sola, apenas la abre, y proyectar desde ahí. La usan personas sin conocimientos técnicos: la prioridad es que sea fácil.

Mi servicio es una ayuda, no un requisito. Quien no lo configure usa Música, Biblia y Anuncios como siempre.

## Diseño

Once imágenes de Jonás, de una ventana de 1440 × 900. Son la referencia de aspecto; sus datos son ejemplos y no van en la app. No llegó `06b-buscador-versiculos`: ese paso se arma con RF-8 y se revisa con una captura.

- **Izquierda:** el panel en vivo y el fondo de proyección, sin cambios.
- **Derecha:** encabezado, stepper, contenido del paso y pie. El stepper y el pie siempre se ven; el contenido se desplaza.
- **Encabezado:** «Servicio del domingo 3 de enero», con la fecha en que se abre la app, «Recuperar el anterior» y «Finalizar servicio».
- **Pie:** «Atrás», «Paso N de 5» y «Siguiente».
- Botones y campos de 44 de alto, solo en Mi servicio y su buscador. Los de ícono miden 36, con un área de 44.
- Letra Inter en toda la interfaz. Título del paso, 18. Círculos del stepper, 36.
- Colores del tema de la app, también en claro.

## Comportamiento

### RF-1. Al abrir

- La app abre en Mi servicio, en el paso 1.
- La bienvenida queda en vivo sin tocar nada. Ninguna pantalla se abre sola: sale en cada una al pulsar Proyectar (spec 025).
- Si el servicio no se finalizó, la app sigue donde se quedó: su lista y lo que estaba en vivo. Un cierre por error cae siempre aquí.
- Si se finalizó, o no había nada en vivo, empieza con la bienvenida.

### RF-2. Stepper

- Se llega a cualquier paso tocándolo. Ninguno es obligatorio y nada bloquea el avance.
- «Atrás» está desactivado en el paso 1. «Siguiente» no aparece en el 5.
- Cambiar de paso no cambia lo que está en vivo ni borra lo escrito.
- Cada paso lleva solo su nombre. El activo muestra su número sobre morado; uno listo, un check; uno pendiente, su número.

| Paso | Está listo cuando |
|---|---|
| Bienvenida | Siempre |
| Lectura inicial | Hay una lectura elegida |
| Alabanza | Hay al menos una canción |
| Predicación | Tiene tema y quién predica. Los versículos son opcionales |
| Anuncios | Siempre, porque «Ofrendas y diezmos» ya está |

### RF-3. Bienvenida

- Empieza con «Bienvenidos a Fraternidad Cristiana». Se edita ahí mismo y la muestra cambia al escribir.
- «Proyectar» la pone en vivo, completa. Escribir no cambia lo que está en vivo.
- El texto se guarda para los próximos cultos. Vacío no se guarda ni se proyecta.

### RF-4. Lectura inicial

- Sin lectura: el botón «Buscar en la Biblia».
- Con lectura: su referencia con la versión, el inicio del texto, «Proyectar» y «Cambiar».
- Elegirla no la proyecta. Solo hay una; «Cambiar» la reemplaza al confirmar.

### RF-5. Alabanza

- Un campo busca por nombre, artista o parte de la letra, sin distinguir mayúsculas ni tildes.
- Cada resultado muestra canción y artista, y la frase si coincide solo por la letra.
- Tocar un resultado agrega la canción y limpia el campo. Las ya agregadas no salen.
- Sin coincidencias: «No hay canciones que coincidan.»
- La lista va numerada, en el orden en que se agregaron. Se puede arrastrar, como hoy, y cada fila se proyecta o se quita.

### RF-6. Predicación

- Campos «Tema» y «Predica», con una muestra de la tarjeta que cambia al escribir.
- «Proyectar tarjeta» la pone en vivo en la parte inferior, sobre el fondo actual y sin caja: el tema grande, centrado y blanco; una línea corta `#ffb457`; el nombre en `#ffe2bd`.
- Una sombra sube desde el borde inferior y se desvanece. El texto entra hacia arriba en 0,6 segundos.
- Un tema largo ocupa más líneas, sin salirse ni cortarse. La tarjeta respeta el tamaño de texto de cada pantalla.
- «Buscar en la Biblia» suma versículos o rangos a la lista. Los seguidos se juntan, como hoy. Cada fila se proyecta o se quita.

### RF-7. Anuncios

- «Ofrendas y diezmos» está siempre, no se quita y lleva la etiqueta «Siempre».
- Al crear un anuncio se elige el tipo: Aviso (por defecto), Cumpleaños o Navidad. Lleva la etiqueta «Solo este culto».
- El ícono y el color del tipo se ven solo en la lista, nunca en la pantalla.
- No se agregan anuncios vacíos ni repetidos. Cada fila se proyecta.
- Un tipo nuevo se agrega definiendo su nombre, ícono, color y animación opcional, sin rehacer la pantalla.

| Tipo | Ícono | Animación prevista |
|---|---|---|
| Ofrendas y diezmos | Monedas | Ninguna |
| Aviso | Megáfono | Ninguna |
| Cumpleaños | Pastel | Confeti |
| Navidad | Copo | Nieve |

### RF-8. Buscador de la Biblia

- Es el que ya existe, con un paso más: al elegir un capítulo muestra su texto completo para leerlo, como en Biblia, y un botón para volver a los capítulos.
- `⌘L` lo abre en los pasos Lectura inicial y Predicación. En los demás pasos y pestañas abre la Biblia, como hoy.
- Lo marcado se ve sombreado. Al arrastrar de un versículo a otro, el sombreado crece con el mouse y el capítulo se desplaza en los bordes.
- Tocar un versículo lo marca y tocar otro marca el rango entre los dos, en cualquier orden. Con un rango marcado, tocar uno empieza de nuevo.
- `⌘` y clic marca o quita versículos sueltos («Juan 3:1-3,5»). `⌘` y arrastrar suma otro tramo a lo marcado.
- El doble clic siempre confirma: sobre lo marcado, lo usa completo; sobre un versículo sin marcar, lo marca como un clic y confirma.
- Abajo se lee la referencia, como «Romanos 8:28-30», y el botón «Usar como lectura» o «Agregar», desactivado sin selección.
- Cerrar sin confirmar no cambia nada. Escape cierra y el foco vuelve al botón que lo abrió.
- Desde la pantalla Biblia funciona como hoy.

### RF-9. En vivo

- Lo que se proyecta aparece en el panel en vivo con su nombre. Su fila lleva borde verde y el texto «En vivo».
- Se proyecta una línea o un versículo a la vez, empezando por el primero. Anterior y Siguiente recorren el resto y paran al final de la canción o del rango.
- Un rango en vivo queda sombreado completo en el capítulo. Las flechas y los clics dentro del rango no salen de él; un clic en otro versículo, fuera del rango, vuelve al capítulo completo. Cambiar de versión conserva el rango.
- Con el capítulo a la vista, `⌘↓` o `⌘↑` suelta el rango sin cambiar lo que está en vivo. Desde ahí las flechas recorren todo el capítulo, y sigue suelto hasta proyectar otra vez el rango desde Mi servicio.
- Quitar algo que está en vivo deja solo el fondo.
- Hacer clic en una fila abre su contenido, como hoy. No lo proyecta.

### RF-10. Animaciones

Cada tipo de anuncio tiene una animación o ninguna. El confeti de Cumpleaños ya está, dibujado por la app, sin librería. La nieve de Navidad queda pendiente: por ahora se proyecta sin ella. Requisitos:

- Cumpleaños: confeti de colores por toda la pantalla, que gira y se mece, con tamaños y velocidades distintos. Navidad: copos más lentos, unos nítidos y otros desenfocados.
- Va detrás del texto, que siempre se lee completo. Dura mientras el anuncio está en vivo.
- Se ve en todas las salidas y en el panel. Si el sistema pide reducir movimiento, el panel no anima; la salida sí.
- No traba la app ni deja procesos ni memoria ocupados. Se prueba también en la iMac Intel.

### RF-11. Una sola lista

- Lo que se agrega desde Música, Biblia o Anuncios aparece en su paso, y al revés. Una canción no se repite.
- El tema y quién predica solo se escriben en Mi servicio.

### RF-12. Finalizar y cerrar

- Finalizar borra el servicio y lo que está en vivo; queda solo el fondo. La bienvenida y «Ofrendas y diezmos» se conservan. «Recuperar el anterior» devuelve también la lectura, el tema y quién predica.
- Al cerrar la app con un servicio sin finalizar, pregunta «¿Finalizar el servicio?»: «Cancelar», «Cerrar sin finalizar» y «Finalizar y cerrar».
- Es una sola ventana: si hay pantallas proyectando, lo avisa ahí mismo. Con el servicio vacío y sin nada en vivo más que la bienvenida, no pregunta por el servicio.
- Si no se puede finalizar, la app no se cierra y lo avisa.

## Accesibilidad

- El estado de un paso nunca depende solo del color. El lector anuncia número, nombre, si está listo y cuál es el actual.
- Todo se puede usar con el teclado, con foco visible. En el buscador, las flechas recorren los versículos, `Enter` elige y `⌘Enter` confirma.
- Los botones que solo tienen ícono llevan nombre y ayuda.

## Criterios

- CA-01: al abrir la app se ve Mi servicio en el paso 1.
- CA-02: la bienvenida queda en vivo sin tocar nada, y ninguna pantalla se abre sola.
- CA-03: sin finalizar, la app vuelve a lo que estaba en vivo; finalizado, empieza con la bienvenida.
- CA-04: cerrar con un servicio sin finalizar pregunta una sola vez, y cada respuesta hace lo que dice.
- CA-05: finalizar borra todo menos los textos fijos y deja solo el fondo; se puede recuperar completo.
- CA-06: editar la bienvenida cambia la muestra al escribir, no lo que está en vivo, y se guarda.
- CA-07: se salta del paso 1 al 5 y se vuelve sin perder datos ni cambiar lo que está en vivo.
- CA-08: el stepper muestra solo nombres, con número o check según el estado.
- CA-09: elegir una lectura no cambia lo que está en vivo, y elegir otra la reemplaza.
- CA-10: se elige un versículo o un rango, tocando primero cualquiera de los extremos o arrastrando, y versículos sueltos con `⌘`.
- CA-11: cerrar el buscador sin confirmar deja todo igual.
- CA-12: una canción se encuentra por nombre, artista o una frase, con o sin tildes. Las agregadas no salen.
- CA-13: la lista respeta el orden en que se agregaron las canciones, y se puede arrastrar.
- CA-14: la tarjeta sale abajo, con el tema y quién predica, y un tema largo se lee completo.
- CA-15: «Ofrendas y diezmos» está en un servicio nuevo y no se puede quitar.
- CA-16: cada anuncio muestra el ícono de su tipo, que no sale en la pantalla.
- CA-17: un anuncio nuevo guarda su tipo. No se agregan vacíos ni repetidos.
- CA-18: un anuncio de Navidad se proyecta bien sin animación.
- CA-19: sin llenar nada, se proyecta desde Biblia, Música y Anuncios.
- CA-20: una canción agregada desde Música aparece en Alabanza, sin duplicarse.
- CA-21: de una canción o un rango sale un solo fragmento, y Siguiente para al final.
- CA-22: quitar lo que está en vivo deja solo el fondo.
- CA-23: la fila en vivo se marca con borde verde y texto.
- CA-24: el recorrido se completa solo con el teclado.
- CA-25: el lector anuncia el número, el nombre y el estado de cada paso.
- CA-26: actualizar la app conserva canciones, anuncios y servicio, y la bienvenida marcada pasa al paso 1.
- CA-27: Música, Biblia, Anuncios, Pantallas y Ajustes funcionan igual.
- CA-28: los botones y campos de Mi servicio miden 44 de alto.
- CA-29: `⌘L` abre el buscador en Lectura inicial y Predicación, y la Biblia en los demás pasos.
- CA-30: el buscador muestra el texto del capítulo elegido.
- CA-31: el doble clic confirma con lo marcado.
- CA-32: un rango en vivo se ve sombreado, y las flechas no salen de él.
- CA-33: un clic dentro del rango lo conserva; uno fuera vuelve al capítulo completo.
- CA-34: cambiar de versión conserva el rango en vivo.
- CA-35: un cumpleaños en vivo muestra confeti detrás del texto, en las pantallas y en el panel; al cambiar o limpiar, desaparece.
- CA-36: si el sistema pide reducir movimiento, el confeti del panel queda quieto.
- CA-37: `⌘↓` o `⌘↑` suelta el rango sin cambiar el texto en vivo, y las flechas ya salen de él.

## Límite

Termina cuando un culto completo se configura y se proyecta desde Mi servicio.

## Fuera de alcance

- La nieve de Navidad, y crear o elegir otras animaciones.
- Elegir el tipo de un anuncio desde la pantalla Anuncios: los que se crean ahí son Avisos.
- Cambios en las demás pantallas, salvo la letra Inter.
- Varios servicios guardados y plantillas.

## Decisiones técnicas

- `ServiceSection` pasa a `reading`, `music`, `verses` y `announcements`. La lectura es un elemento más del servicio, en su propia sección.
- `ServicePlan` agrega el texto de bienvenida y un `Sermon` con tema y quién predica. «Ofrendas y diezmos» es un valor fijo del código.
- `AnnouncementKind`, en `core`, lleva su `OccasionAnimation` opcional. El nombre, ícono y color están en `presenter`.
- `Fragment` agrega su composición: pantalla completa o tarjeta inferior. Una sesión anterior se lee como pantalla completa.
- Base de datos, versión 5: tipo de anuncio y una tabla con el tema y quién predica. El anuncio marcado como bienvenida pasa a ser la bienvenida fija.

## Tests que cambian

Aprobados antes, chocan con lo decidido aquí:

| Test | Cambio |
|---|---|
| `service_plan_test.dart` y `service_storage_test.dart` | Desaparece la sección de bienvenida y marcar un anuncio con la mano |
| `service_plan_panel_test.dart` | Las cuatro secciones y la mano se reemplazan por los pasos. Arrastrar, abrir y quitar se conservan |
| `finish_service_test.dart` | «finishing does not change what is live»: ahora deja solo el fondo. Los demás abren antes su paso |
| `close_guard_test.dart` | Solo su preparación: necesita un servicio vacío |
| Los que abren un elemento desde Mi servicio | Un toque más, para abrir su paso |
| `library_app.dart` y `operator_panel.dart` | Entran a Música al empezar, porque la app ya no abre ahí |
