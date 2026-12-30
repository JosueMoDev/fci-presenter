# 024 - Degradado por pantalla

Estado: **terminada, probada en la app real el 2026-12-30**

Agrega a cada pantalla el control que la spec 007 dejó fuera: elegir la intensidad del degradado que va sobre la imagen de fondo.

## Problema

Mientras hay texto, la imagen de fondo lleva encima un degradado que la oscurece entre un 65 y un 76 %. En algunas pantallas, por su contraste, la imagen casi no se ve. La intensidad es fija y la misma para todas.

## Comportamiento

### Botón

- Cada tarjeta de Pantallas tiene un botón con un ícono de transparencia, un círculo relleno a medias, a la derecha de **Aa**. Al pasar el ratón dice «Degradado de la imagen», y el lector de pantalla dice también su porcentaje.
- Solo aparece si el fondo de proyección es una imagen. Con un fondo de color no hay degradado que ajustar.
- Funciona aunque la pantalla no esté proyectando.

### Ventana

- Es igual a la de «Tamaño del texto»: título «Degradado de la imagen», nombre de la pantalla, ejemplo, barra, **Restablecer**, **Cancelar** y **Guardar**.
- El ejemplo tiene la proporción de esa pantalla, su imagen, su tema y su tamaño de texto. Si hay texto en vivo, usa ese texto; si no, uno de ejemplo.
- La barra tiene cuatro puntos: **25, 50, 75 y 100 %**, con el porcentaje debajo del elegido. A la izquierda, junto a un círculo vacío, la imagen se ve más; a la derecha, junto a uno relleno, más oscura.
- El inicial es **100 %**, el degradado de hoy, y su punto se distingue en claro. No se puede quitar del todo.
- Con menos de 100 % aparece un aviso: «Con una imagen clara, el texto puede leerse peor».
- Al mover la barra cambian solo el ejemplo y el aviso. **Guardar** cambia la pantalla en ese momento. **Cancelar** y `Esc` cierran sin cambiar nada.
- **Restablecer** lleva la barra a 100 %, y espera a Guardar.

### Dónde se ve

- En la salida, en el dibujo de su tarjeta y en su vista previa de la izquierda.
- Con **Solo fondo** sigue sin haber degradado.

### Guardado

- Se guarda por pantalla, no por imagen. Vuelve al reconectarla y al abrir la app de nuevo.
- Si se cambia a un fondo de color, se conserva para cuando vuelva una imagen.
- Una pantalla nueva empieza en 100 %.
- Si no se puede guardar, vale hasta cerrar la app y se avisa.

## Contraste

La regla de hoy pide un contraste de 4,5 a 1 incluso sobre una imagen blanca. Con 100 % se cumple. Por debajo, depende de la imagen. Sobre una totalmente blanca, en la parte donde menos oscurece:

| Intensidad | Letra blanca | Letra lila |
|---|---|---|
| 100 % | 7,0 | 5,5 |
| 75 % | 3,8 | 3,0 |
| 50 % | 2,3 | 1,8 |
| 25 % | 1,5 | 1,2 |

Sobre una imagen oscura el texto se lee bien aun con poco degradado. Por eso la regla pasa a ser: **el valor inicial siempre la cumple, y bajarlo es una decisión del operador**, que la ve en el ejemplo antes de guardar.

## Criterios

- CA-01: con una imagen de fondo, cada tarjeta tiene su botón. Con un fondo de color, ninguna.
- CA-02: la ventana dice el nombre de la pantalla, marca su valor actual y su ejemplo tiene su proporción, su imagen y su tamaño de texto.
- CA-03: mover la barra cambia el ejemplo, y no la salida ni lo guardado.
- CA-04: Guardar cambia la salida, el dibujo y la vista previa de esa pantalla, sin cambiar el fragmento en vivo ni el modo.
- CA-05: las demás pantallas no cambian.
- CA-06: Cancelar y `Esc` no cambian nada.
- CA-07: la oscuridad del degradado es el porcentaje elegido de la de hoy.
- CA-08: con 100 %, la salida es idéntica a la de hoy y mantiene el contraste de 4,5 a 1.
- CA-09: el valor vuelve al reconectar, al abrir la app de nuevo y al pasar por un fondo de color.
- CA-10: los ajustes guardados antes de esta spec se leen sin perder nada. Un valor dañado o desconocido se toma como 100 %.
- CA-11: el degradado, el tamaño del texto y los Ajustes no se borran entre sí.
- CA-12: si falla el guardado, el valor se aplica igual y aparece el aviso.
- CA-13: la ventana se usa completa con el teclado, y al cerrarla el foco vuelve al botón.
- CA-14: en 1280 × 800 y en 800 × 700 no se corta nada. En 1280 × 800 los tres botones caben en una fila.
- CA-15: Restablecer no cambia la pantalla hasta Guardar, y el aviso de lectura solo aparece por debajo de 100 %.
- CA-16: si la ventana está abierta y el fondo deja de ser una imagen, se cierra sin cambiar nada.
- CA-17: en la app real, el PA278QV y Sidecar muestran la misma imagen, cada uno con su intensidad.

## Límite

Termina cuando el operador puede ajustar cuánto se ve la imagen en una pantalla sin afectar a las demás, y ese valor se conserva.

## Fuera de alcance

- Oscurecer más que hoy, o quitar el degradado del todo.
- Un valor distinto para cada imagen.
- Cambiar el color o la forma del degradado.
- Medir la imagen para elegir el valor automáticamente.
- El brillo o el contraste de la pantalla.

## Decisiones técnicas

- `AppSettings` guarda la intensidad por el identificador de la pantalla, como el tamaño del texto. Sin migración ni dependencias nuevas.
- `OutputView` recibe la intensidad y se la pasa a `TextScrim`. El motor y `ProjectionState` no cambian.
- La ventana y la barra se comparten con la de la spec 023, sin cambiar cómo se ve esa.
- Al implementarla se actualizan `docs/proyeccion.md`, por la regla del contraste, `docs/producto.md`, `docs/interfaz.md` y `docs/datos.md`.

## Riesgo

- Con poco degradado y una imagen clara, la congregación puede no leer el texto. Lo reducen el ejemplo, el aviso y Restablecer. Activar la sombra de la letra en Ajustes también ayuda.
- Si al cambiar de puerto macOS da otro identificador a la pantalla, empieza de nuevo en 100 %.
