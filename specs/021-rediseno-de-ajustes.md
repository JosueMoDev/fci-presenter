# 021 - Rediseño de Ajustes

Estado: **implementada, pendiente de probar en la app real**

Cambia la presentación de la pestaña de las specs 011, 012 y 015. Lo que hace cada ajuste sigue igual, salvo dos opciones que se reemplazan: el amarillo por lila, y la alineación a la izquierda por texto justificado.

## Problema

- Los ajustes están en una sola columna y hay que desplazarse para verlos todos. Al cambiar una opción, el ejemplo puede quedar fuera de la vista.
- Los botones solo tienen texto: hay que elegir una opción para saber cómo se ve.
- El tema de proyección, que es lo más extenso, aparece después de la Biblia.

## Comportamiento

### Distribución

Con espacio suficiente, dos columnas iguales, en este orden:

| Zona | Izquierda | Derecha |
|---|---|---|
| Tema de proyección | Ejemplo | Letra y Grosor |
| | Tamaño máximo | Color del texto |
| | Alineación | Sombra |
| Línea divisoria | | |
| Biblia y Apariencia | Biblia: versión por defecto | Apariencia |
| Carpeta de recursos | A todo el ancho | |
| Pie fijo | | Restablecer y Aplicar |

- Con la ventana en 1280 × 800 se ve todo sin desplazarse.
- Si no cabe a lo alto, se desplaza el contenido y el pie sigue a la vista.
- Si no cabe a lo ancho, todo pasa a una columna, en el mismo orden.

### Medidas

El diseño es el de la captura aprobada, sin variaciones. Medidas tomadas de ella, con una tolerancia de 2 píxeles:

| Elemento | Medida |
|---|---|
| Ejemplo | Todo el ancho de su columna, en 16:9 |
| Espacio entre columnas | 18 |
| Botones de Letra y Grosor | 49 de alto |
| Los demás botones de opción | 38 de alto |
| Espacio entre botones | 8 |

### Opciones

- Las opciones de cada grupo llenan el ancho de su columna. Las versiones de la Biblia pasan a otra línea si no caben.
- Cada opción lleva una muestra junto a su nombre:

| Grupo | Muestra |
|---|---|
| Letra | `Aa` en la letra sencilla y en la letra con serifa |
| Grosor | `Aa` delgada y gruesa |
| Tamaño máximo | Una `A` grande, mediana o pequeña |
| Color del texto | Un círculo con el color que se proyecta |
| Alineación | Un ícono de líneas centradas o parejas |
| Sombra | Una `A` sin sombra y con sombra |
| Apariencia | Un cuadro mitad claro y mitad oscuro, uno claro y uno oscuro |
| Biblia | Ninguna, solo la abreviatura |

- La opción elegida tiene borde morado y fondo morado suave, en lugar del relleno morado de hoy.
- La `Aa` tiene el mismo tamaño que las demás muestras.
- Las muestras no cambian con lo elegido en otros grupos. Para ver la combinación está el ejemplo.

### Color lila

- El color del texto **Lila**, `#E9E0FF`, reemplaza al **Amarillo**. Es un morado muy claro, casi blanco.
- Se lee al menos tan bien como el amarillo: 4,3 a 1 en el peor punto de los fondos de la app; el amarillo tenía 4,2.
- Quien tenía guardado el amarillo pasa al blanco, que es el color del inicio. Sus demás ajustes se conservan.

### Texto justificado

- **Justificado** reemplaza a **Izquierda**. Las líneas llenan el ancho de la pantalla, menos la última de cada frase, que empieza a la izquierda, igual que la cita.
- Una frase que cabe en una sola línea empieza a la izquierda, sin estirarse.
- Quien tenía guardada la izquierda pasa al centro, que es la alineación del inicio.

### Botones de versión de la pestaña Biblia

- La versión elegida toma el mismo estilo que las opciones de Ajustes.

### Carpeta de recursos

- Una tarjeta con un ícono, el título **Carpeta de recursos** (antes «Carpeta de imágenes»), la ruta y los botones **Cambiar ubicación** y **Abrir carpeta**, con sus íconos.
- No muestra el número de imágenes. Reemplaza al CA-06 de la spec 012.
- Debajo de la ruta solo aparece un texto si la carpeta no se puede usar.
- Al aplicar una ubicación nueva, la ventana que pide confirmar muestra el título **Mover la carpeta de recursos**, cuántos archivos se mueven, y la ruta anterior y la nueva unidas por una línea, con **Cancelar** y **Mover**. Es la segunda captura aprobada.
- Una ruta larga se recorta en la tarjeta y se lee completa al pasar el ratón.

## Criterios

- CA-01: con la ventana en 1280 × 800, todos los ajustes y el pie se ven sin desplazarse.
- CA-02: en una ventana de 800 × 700 los ajustes van en una columna, sin cortarse, y Aplicar sigue a la vista.
- CA-03: el orden es Tema de proyección, Biblia, Apariencia y Carpeta de recursos, con el ejemplo junto a Letra y Grosor.
- CA-04: cada opción del tema y de Apariencia muestra su muestra. Las de letra, grosor y color usan la misma letra, grosor y color que se proyectan.
- CA-05: la opción elegida se distingue por el borde y el fondo, y se anuncia como elegida al lector de pantalla.
- CA-06: en claro y en oscuro, los textos de los botones tienen un contraste mínimo de 4,5 a 1, y las muestras de color se distinguen del botón.
- CA-07: la tarjeta de la carpeta muestra la ruta y los avisos de la spec 012, sin el número de imágenes. Una ruta larga no desplaza ni tapa los botones.
- CA-08: los criterios de las specs 011, 012 y 015 se siguen cumpliendo. En sus tests solo cambian las opciones reemplazadas y el número de imágenes.
- CA-09: las medidas son las de la captura aprobada.
- CA-10: en la pestaña Biblia, la versión elegida tiene el estilo nuevo.
- CA-11: el color del texto se elige entre blanco, crema y lila, y el lila tiene un contraste mínimo de 4,2 a 1 sobre los fondos de la app.
- CA-12: unos ajustes guardados con amarillo abren en blanco, y con izquierda en el centro. Lo demás se conserva.
- CA-14: en cada botón, la muestra y su nombre están alineados: las letras sobre la misma línea y los íconos centrados.
- CA-15: la ventana para mover la carpeta muestra el número de archivos y las dos rutas completas.
- CA-16: los botones con texto del panel y de las ventanas tienen el mismo alto, 38.
- CA-13: con Justificado, las líneas de un versículo largo llenan el ancho, y la cita y las frases cortas empiezan en el margen.

## Límite

Termina cuando la pestaña Ajustes tiene la distribución y las muestras descritas, y todos los ajustes funcionan como antes.

## Fuera de alcance

- Otros ajustes u opciones nuevas.
- La vista previa, sus botones, el fondo de proyección y las pestañas.
- El manejo con Tab y Enter, que es la etapa 5 de accesibilidad.

## Decisiones técnicas

- Cambia `presenter`. En `core` solo cambian un color y una alineación del texto. Sin migración de la base de datos.
- Los íconos nuevos se dibujan en `line_icons.dart`. Sin dependencias nuevas.
- Al terminar se actualiza la descripción de Ajustes en `docs/interfaz.md`.
