# 010 - Lectura de la Biblia

Estado: **implementada y probada en la app real el 2026-12-29**

Cambia partes de la spec 005. Los números 007 a 009 están reservados para fondos, fechas y temas.

## Problema

- La pestaña Biblia abre vacía: hay que buscar para ver algo.
- Los botones de versión tapan el texto que se está leyendo.
- Al cambiar de versión, la lectura cambia pero lo proyectado sigue en la anterior.
- Agregar versículos al servicio es lento, y cada uno queda como un elemento aparte.
- En pantalla, la base del versículo muestra el nombre largo de la versión con sus derechos.

## Comportamiento

### Al abrir la app

- La pestaña Biblia siempre empieza en Génesis 1. No se proyecta nada.
- Siempre empieza en la RVR1960. Cambiar de versión vale hasta cerrar la app.
- Elegir otra versión por defecto, y guardarla en la base de datos, será parte de la feature de ajustes.
- Si esa versión no se puede leer, o no está en esa computadora, abre Génesis 1 en la siguiente que funcione, empezando por la RVR1909.

### Botones de versión

- Van en una franja fija encima del capítulo, debajo del buscador. Nunca tapan el texto.
- Ocupan el lugar del botón "Agregar … al servicio", que desaparece.
- Las flechas de capítulo siguen a los lados, fuera del texto.

### Cambiar de versión con un versículo en vivo

Esto evita que el operador cambie de versión y la pantalla se quede en la anterior. Solo vale para la Biblia.

- Si el versículo en vivo es del capítulo abierto, la proyección pasa a la nueva versión: texto y cita.
- Si está en vivo una canción, un anuncio o un versículo de otro capítulo, no cambia.
- El cambio es directo: la pantalla nunca queda vacía. Si estaba en negro o en solo fondo, sigue así.
- Se busca el mismo número de versículo. Si la nueva versión no lo tiene, lo que está en vivo se queda y la app lo avisa.
- Si la nueva versión une versículos, se proyecta el grupo que contiene ese número.

### Agregar al servicio con doble clic

- Un doble clic en un versículo lo agrega a Mi servicio y no lo proyecta. Sale un aviso corto con la cita.
- Un clic sigue proyectando. Espera un cuarto de segundo, para saber si viene el segundo clic. Los números del teclado siguen siendo inmediatos.
- Los versículos seguidos del mismo capítulo y versión se juntan en un solo elemento: `Génesis 1:1-5 · RVR1960`. No importa en qué orden se agreguen.
- Si no son seguidos, quedan en elementos separados. Al agregar el que falta en medio, se juntan.
- Agregar uno que ya está no lo repite.
- Al abrir el elemento se ve el capítulo, con esos versículos marcados desde el primero. Se proyectan uno por uno.
- La X quita el elemento completo.
- El clic derecho deja de usarse.

### Base del versículo

- En la vista previa y en las salidas dice solo la cita y la versión corta: `Génesis 1:1 · RVR1960`.
- El nombre largo y los derechos quedan al final del capítulo, en el panel del operador.

## Criterios

- CA-01: al abrir la app, la Biblia muestra Génesis 1 en la RVR1960 y no proyecta nada, aunque antes se usara otra.
- CA-02: en cada versión presente se abren todos los capítulos de los 66 libros, con al menos un versículo. Si a una versión le falta alguno, la prueba falla e indica cuál.
- CA-03: si la versión por defecto está dañada, se abre Génesis 1 en otra.
- CA-04: los botones de versión no se superponen con el texto, en ventana ancha ni angosta.
- CA-05: cambiar de versión actualiza el versículo en vivo del capítulo abierto, en la vista previa y en las salidas.
- CA-06: el cambio nunca deja la pantalla vacía y conserva pantalla negra y solo fondo.
- CA-07: no cambia lo que está en vivo si es una canción, un anuncio o un versículo de otro capítulo.
- CA-08: si el versículo no existe o la versión no se puede leer, lo que está en vivo se queda y la app lo avisa.
- CA-09: un doble clic agrega el versículo y no cambia lo que está en vivo.
- CA-10: un clic proyecta después de la espera corta.
- CA-11: los versículos seguidos forman un solo elemento, en cualquier orden y sin repetirse.
- CA-12: el elemento con varios versículos vuelve igual al reabrir la app, y se abre con todos marcados.
- CA-13: la base muestra solo cita y versión corta.

## Límite

Termina cuando la pestaña Biblia abre en Génesis 1, cambia de versión también en vivo y agrega versículos con doble clic. Solo cambia la Biblia y su sección en Mi servicio.

## Fuera de alcance

- Proyectar varios versículos juntos en una misma pantalla.
- Juntar versículos de capítulos distintos.
- La pantalla de ajustes, donde se elegirán la versión por defecto y los temas.
- Cambiar la búsqueda y el selector de libros.

## Pruebas aprobadas que cambian

La spec 005 pedía que cambiar de versión nunca tocara lo que está en vivo, y que el clic derecho marcara. Esas pruebas se reemplazan por las de esta spec.

La prueba que recorre todas las Biblias, de `local_bible_provider_test.dart`, exige lo mismo que antes y ahora da la lista completa de lo que falta. La simulación de una Biblia dañada pasó de `slow_bible.dart` a `fake_bible.dart`.

## Datos medidos

Las cuatro versiones actuales tienen los 1189 capítulos, ninguno vacío, y Génesis 1 tiene 31 versículos en todas. Algunos capítulos no numeran igual los versículos: por ejemplo, Job 38 a 40 reparte distinto su final, y NTV y NVI no traen algunos, como Mateo 17:21 en la NVI. Por eso existe la regla del versículo que falta.
