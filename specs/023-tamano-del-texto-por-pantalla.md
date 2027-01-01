# 023 - Tamaño del texto por pantalla

Estado: **terminada, probada en la app real el 2026-12-30**

Agrega el botón «Aa Texto» que la spec 022 dejó fuera.

## Problema

El tamaño del texto se elige en Ajustes y vale para todas las pantallas. Un tamaño que se lee bien en el proyector puede ser demasiado grande en un monitor cercano, y bajarlo en Ajustes lo baja en todas.

## Comportamiento

### Botón

- Cada tarjeta de Pantallas tiene un botón **Aa**, con borde, a la derecha del botón de proyectar. Si no caben juntos, va debajo.
- Funciona aunque la pantalla no esté proyectando.
- El botón no muestra el porcentaje. El lector de pantalla sí lo dice.

### Ventana

- Se titula «Tamaño del texto» y debajo dice el nombre de la pantalla.
- Muestra un ejemplo con la proporción de esa pantalla, el fondo y el tema actuales. Si hay texto en vivo, usa ese texto; si no, uno de ejemplo.
- Debajo va una barra deslizante con siete puntos, entre una `Aa` pequeña y una grande: **70, 80, 90, 100, 110, 120 y 130 %**. El del centro es 100 %, el tamaño inicial, y se distingue en claro.
- Debajo del punto elegido se lee su porcentaje, desde que se abre la ventana.
- La barra se detiene solo en esos puntos. Se mueve arrastrando, con un clic o con `←` y `→`.
- Al moverla cambia solo el ejemplo.
- **Guardar** la guarda y cambia la pantalla en ese momento. **Cancelar** y `Esc` cierran sin cambiar nada.
- **Restablecer** lleva la barra a 100 %. No cambia la pantalla hasta pulsar Guardar.

### Tamaño

- El porcentaje se aplica al tamaño que la app ya calcula para ese texto en esa pantalla. Así se nota también en los textos largos, que ya salen reducidos, al bajarlo.
- Se aplica igual al texto y a su cita.
- Se suma al tamaño máximo de Ajustes, que sigue valiendo para todas las pantallas.
- Al agrandar, el texto crece hasta donde quepa dentro del margen y nunca se corta. Uno largo que ya llena la pantalla no crece más.

### Dónde se ve

- En la salida, en el dibujo de su tarjeta y en su vista previa de la izquierda.
- El ejemplo de Ajustes no cambia, porque es de todas las pantallas.

### Guardado

- Se guarda por pantalla. Vuelve al reconectarla y al abrir la app de nuevo.
- Una pantalla nueva empieza en 100 %.
- Si no se puede guardar, vale hasta cerrar la app y se avisa, igual que en Ajustes.

## Medidas

Tomadas de la captura aprobada, que está al doble de tamaño, con una tolerancia de 2 píxeles:

| Elemento | Medida |
|---|---|
| Ancho de la ventana | 560 |
| Margen interior | 24 |
| Ejemplo | 512 de ancho, si la proporción y el alto de la ventana lo permiten |
| Barra | 6 de alto, con el control de 26 y los puntos de 4 |
| Botones | 38 de alto, el estándar de la app; en la captura miden 44 |

## Criterios

- CA-01: cada tarjeta tiene su botón, esté proyectando o no. El botón dice solo «Aa».
- CA-02: la ventana dice el nombre de la pantalla, marca su tamaño actual con su porcentaje y su ejemplo tiene la proporción de esa pantalla.
- CA-03: elegir un tamaño cambia el ejemplo, y no la salida ni lo guardado.
- CA-04: Guardar cambia la salida, el dibujo y la vista previa de esa pantalla, sin cambiar el fragmento en vivo ni el modo.
- CA-05: las demás pantallas no cambian.
- CA-06: Cancelar y `Esc` no cambian nada.
- CA-07: en un texto corto y en uno largo, hasta el 100 % el tamaño del texto y el de la cita son el porcentaje elegido del que tenían al 100 %. Por encima crecen hasta ese porcentaje o hasta donde quepan. Nada se corta.
- CA-08: al 100 %, la salida es idéntica a la de hoy.
- CA-09: el tamaño vuelve al reconectar la pantalla y al abrir la app de nuevo.
- CA-10: los ajustes guardados antes de esta spec se leen sin perder nada. Un porcentaje dañado o desconocido se toma como 100 %.
- CA-11: aplicar cambios en Ajustes no borra los tamaños por pantalla, y cambiar un tamaño no borra los ajustes.
- CA-12: si falla el guardado, el tamaño se aplica igual y aparece el aviso.
- CA-13: la ventana se usa completa con el teclado, incluida la barra con `←` y `→`, y al cerrarla el foco vuelve al botón.
- CA-14: con la ventana de la app en 1280 × 800 y en 800 × 700, los botones y la ventana de tamaño no se cortan.
- CA-15: en la app real, con el PA278QV y Sidecar proyectando a la vez, cada uno muestra su propio tamaño.

- CA-16: la barra tiene siete puntos, con 100 % en el centro, y solo se detiene en ellos.
- CA-17: Restablecer lleva la barra y el ejemplo a 100 %, sin cambiar la pantalla hasta Guardar.
- CA-18: las medidas son las de la captura aprobada.

## Límite

Termina cuando el operador puede reducir o agrandar el texto de una pantalla sin afectar a las demás y ese tamaño se conserva.

## Fuera de alcance

- Agrandar por encima del 130 %.
- Letra, color, alineación o fondo distintos por pantalla.
- Un tamaño distinto para canciones, Biblia y anuncios.
- Una tecla para cambiar el tamaño.

## Decisiones técnicas

- `AppSettings` guarda el tamaño de cada pantalla por su identificador. Va en el mismo registro de los ajustes, sin migración.
- Cada salida se crea con el identificador de su pantalla para leer su tamaño. El motor y `ProjectionState` no cambian.
- El porcentaje se aplica al tamaño que se calcula hoy. Si pasa de 100 %, se limita al más grande que quepa en el margen.
- Sin dependencias nuevas.
- Al implementarla se actualizan `docs/producto.md`, `docs/proyeccion.md`, `docs/interfaz.md` y `docs/datos.md`.

## Riesgo

- La pantalla se reconoce por el identificador que da macOS. Si cambia al usar otro puerto o adaptador, empieza de nuevo en 100 %. Se comprueba con el PA278QV y Sidecar en la CA-15.
- Un 60 % guardado durante las pruebas ya no existe en la barra y se toma como 100 %.
- Con el tamaño «pequeño» de Ajustes y 70 % aquí, el texto queda en cerca del 40 % del máximo. El ejemplo permite verlo antes de aplicar.
