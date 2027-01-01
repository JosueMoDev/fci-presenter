# 048 - Rendimiento

Estado: **idea por madurar**. Primero se mide; los cambios se eligen con los resultados.

## Problema

En la versión de Electron las animaciones se ven a tirones. En la laptop, la app nativa va bien. No se sabe todavía cuánto se debe a la computadora, a Electron o a cómo se dibuja, y la meta de fluidez no está escrita en ningún lado.

## Qué se sabe

| Versión | Dónde | Resultado |
|---|---|---|
| Nativa | Laptop con M1 | Va bien, según el equipo. Falta revisar el ejecutable release |
| Electron para Intel | Laptop con M1 | Se ven los bordes y las animaciones van a tirones. Es el instalador del 2026-12-31 a las 14:41, anterior a los arreglos |
| Electron para Intel | iMac con High Sierra | Falta medir con el instalador nuevo |

- En la M1, la versión para Intel corre traducida por Rosetta. Sirve para revisar cómo se ve, pero no para juzgar su velocidad: eso se mide en la iMac.
- En Electron, cada cuadro redibuja la ventana entera, y el panel y cada salida son ventanas separadas.

### Ya hecho, falta comprobarlo

- La ventana de salida de Electron pide esquinas rectas (spec 027, CA-27).
- En Electron, la vista previa del panel se ve quieta (spec 042).
- **Ventana > Diagnóstico de gráficos** dice qué tarjeta se usa y a cuántos cuadros por segundo va cada salida.

## Comportamiento

### Primero, medir

- Las mismas pruebas en las tres combinaciones de la tabla: abrir la app, cambiar de línea, buscar, cambiar de fondo, cada una de las once animaciones, un video y una hora de uso.
- Se anotan los cuadros por segundo, el tiempo del clic a la pantalla y la memoria al empezar y al terminar.

### Después, mejorar

Ideas, de menor a mayor cambio. Solo se hacen las que la medición justifique:

1. Usar la tarjeta gráfica, si el diagnóstico dice que no se está usando.
2. Bajar a 30 cuadros por segundo parejos en las computadoras que no llegan a 60. Se ve mejor que una velocidad que sube y baja.
3. Menos piezas en las animaciones más pesadas.
4. Dibujar la salida a 1080p cuando la pantalla es 4K y la computadora no da abasto.
5. Guardar ya dibujados la letra y el fondo mientras hay una animación, si eso no hace más lento el cambio de línea.
6. Preparar una versión de Electron para Apple Silicon solo si se llegara a necesitar. Para las Mac nuevas ya existe la nativa.

## Criterios

- CA-01: del clic a la pantalla, menos de 100 ms de mediana, también con una animación encendida.
- CA-02: en la laptop, las once animaciones van a unos 60 cuadros por segundo.
- CA-03: en la iMac, las once van parejas a 30 cuadros por segundo o más.
- CA-04: buscar, abrir un capítulo o guardar no produce tirones en la pantalla.
- CA-05: tras una hora de uso, la memoria se estabiliza.
- CA-06: la proyección cubre toda la pantalla, también las esquinas, en las dos versiones.
- CA-07: ninguna mejora cambia cómo se ven la letra, los fondos ni lo que está en vivo.

## Límite

Termina cuando las dos versiones cumplen las metas, medidas en sus computadoras.

## Fuera de alcance

- Cambiar de tecnología o reescribir la app.
- Funciones nuevas.

## Relación con otras specs

- Completa el ensayo pendiente de la spec 030 (CA-11 a CA-13).
- Conviene terminarla antes de la 045: los fondos en movimiento exigen más que las animaciones de hoy.

## Preguntas

1. ¿Qué pantalla o proyector usa la iglesia, y con qué resolución? 4K exige cuatro veces más que 1080p.
2. ¿Qué modelo y año es la iMac? Está en el menú Apple, **Acerca de esta Mac**, junto con su tarjeta gráfica.
3. Además de las animaciones, ¿algo más se siente lento: abrir la app, buscar, cambiar de línea?
