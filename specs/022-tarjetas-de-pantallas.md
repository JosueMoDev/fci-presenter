# 022 - Tarjetas de pantallas

Estado: **terminada, probada en la app real el 2026-12-30 con el PA278QV y Sidecar. AirPlay queda para la prueba general del MVP**

Cambia la presentación de la pestaña Pantallas de la spec 003. Abrir y cerrar salidas funciona igual.

## Problema

- Cada pantalla ocupa todo el ancho y solo dice su nombre y su resolución. Con dos parecidas cuesta saber cuál es cuál.
- No se ve qué está mostrando cada una.

## Comportamiento

### Distribución

- El título y la explicación siguen arriba. Debajo van las tarjetas, dos por fila y del mismo alto. Si no caben, una por fila.
- Cada tarjeta tiene, de arriba abajo: el dibujo del dispositivo, el nombre con su estado, la marca, una línea, la resolución y la conexión en dos filas, con la etiqueta a la izquierda y el dato a la derecha, y el botón.
- La que está proyectando lleva borde morado y fondo morado suave detrás del dibujo.

### Dibujo

- Un monitor con pie. Si es un iPad con Sidecar, una tableta.
- La pantalla dibujada tiene la proporción real de esa pantalla.
- Si está proyectando, muestra lo mismo que su salida, con el fondo y el tema. Si no, dice «Sin proyectar».

### Datos

| Dato | Cómo se muestra | Si no se conoce |
|---|---|---|
| Nombre | El que da el sistema. Uno largo se recorta y se lee completo al pasar el ratón | Siempre se conoce |
| Estado | **Proyectando**, con un punto verde, o **Sin proyectar**, con un punto gris | Siempre se conoce |
| Marca | Debajo del nombre | No aparece |
| Resolución | `2560 × 1440 px` | Siempre se conoce |
| Conexión | Un ícono: Cable, AirPlay o Sidecar. Su nombre sale al pasar el ratón y lo lee el lector de pantalla. Simplificado el 2026-12-30, a petición del equipo | No aparece |

- Nunca se muestra un dato supuesto.
- El verde es una excepción al color de acento único, solo para este estado.

### Botón

- **Proyectar**, relleno, abre la salida. **Dejar de proyectar**, con borde morado, la cierra.
- Si es la pantalla donde está el panel, dice **Proyectar en ventana pequeña**, porque ahí la salida no se abre completa.
- El botón «Aa Texto» del diseño llega con la spec 023. Hasta entonces no se muestra.

### Lo que sigue igual

- Las pantallas se detectan solas, y la integrada de una laptop no aparece.
- Los avisos «Conecta un proyector o un monitor externo» y «No se pudo cambiar la salida».
- Desconectar una pantalla no cambia lo que está en vivo ni las demás.

## Medidas

Tomadas de la captura aprobada, con una tolerancia de 2 píxeles:

| Elemento | Medida |
|---|---|
| Margen del panel | 24 |
| Espacio entre tarjetas | 16 |
| Zona del dibujo | 216 de alto |
| Margen de los datos | 18 |
| Esquinas de la tarjeta | 18 |
| Botón | 38 de alto, el estándar de la app; en la captura mide 44 |

## Criterios

- CA-01: con la ventana en 1280 × 800, dos pantallas se ven en una fila, con tarjetas del mismo tamaño y sin desplazarse.
- CA-02: en una ventana de 800 × 700 nada se corta ni se sale de su tarjeta.
- CA-03: la tarjeta que proyecta se distingue por el borde, el fondo y el estado. Las demás dicen «Sin proyectar».
- CA-04: el dibujo de la que proyecta cambia con lo que está en vivo y tiene la proporción de esa pantalla.
- CA-05: se ven el nombre, la marca y la resolución. Sin marca conocida, esa línea no aparece.
- CA-06: cada tipo de conexión tiene su ícono y su nombre. Sin dato, la conexión no aparece.
- CA-07: Proyectar abre la salida y Dejar de proyectar la cierra, sin cambiar lo que está en vivo.
- CA-08: en la pantalla del operador, el botón avisa que será una ventana pequeña.
- CA-09: un iPad con Sidecar se dibuja como tableta, y lo demás como monitor.
- CA-10: en claro y en oscuro, los textos y el estado tienen un contraste mínimo de 4,5 a 1.
- CA-11: si el sistema no envía la marca o la conexión, la pantalla aparece igual y se puede proyectar.
- CA-12: las medidas son las de la captura aprobada.
- CA-13: en la app real, el PA278QV y Sidecar muestran su marca y su conexión correctas, o ninguna.

## Límite

Termina cuando el operador reconoce cada pantalla por su tarjeta y puede proyectar en ella desde ahí.

## Fuera de alcance

- El tamaño del texto por pantalla: es la spec 023.
- La vista previa de la izquierda y sus controles.
- Cambiar la resolución, ordenar las pantallas o ponerles otro nombre.
- Los datos de marca y conexión en Windows y Linux.

## Decisiones técnicas

- `Output` recibe la marca, la conexión y el tipo de dispositivo, todos opcionales. El motor no cambia.
- La marca sale del código de fabricante que da macOS, con una lista corta de marcas.
- macOS no tiene una función pública para la conexión. Es por cable si la pantalla está en el registro de hardware, que solo se consulta. Sidecar y AirPlay se reconocen por el nombre que da el sistema.
- Sin dependencias nuevas ni migración.

## Riesgo

- El dato de la conexión puede faltar, o cambiar entre Intel, Apple Silicon y versiones de macOS. Se prueba primero, antes de escribir los tests, en la Mac con M1. La Intel se comprueba en la prueba general del MVP.
- Una pantalla por AirPlay cuyo nombre no diga «AirPlay» se queda sin ícono.
- Si la prueba no da un dato fiable, la conexión se quita de esta spec y se consulta.
