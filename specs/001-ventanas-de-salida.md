# 001 - Validación de las ventanas de salida

Estado: **aprobada el 2026-12-29**

## Problema

Toda la app depende de abrir ventanas de proyección en otras pantallas sin interrumpir lo que está en vivo. `multiview_desktop` 2.1.0 promete hacerlo con un solo motor y un solo estado, pero su documentación no menciona diferencias entre Intel y Apple Silicon ni la versión mínima de macOS. Además, exige modificar el código nativo de arranque.

Conviene saber si sirve antes de construir sobre él. El resultado es una decisión: adoptarlo o pasar a `desktop_multi_window`.

## Comportamiento

Un prototipo desechable en `spikes/001-ventanas/`, con datos fijos:

- Una ventana de operador con la lista de pantallas detectadas y cinco líneas de texto de ejemplo.
- Un botón por pantalla para abrir o cerrar su salida.
- Un clic en una línea la muestra en todas las salidas abiertas, sobre un degradado.

## Criterios

| Id | Criterio |
|---|---|
| CA-01 | La app lista las pantallas conectadas, con su nombre o identificador y su resolución |
| CA-02 | La salida se abre en la pantalla elegida, la cubre completa y no muestra bordes, barra de título, barra de menú ni Dock |
| CA-03 | Con dos salidas abiertas, ambas muestran la misma línea tras un clic |
| CA-04 | Del clic al fragmento dibujado pasan menos de 100 ms en al menos 95 de 100 cambios |
| CA-05 | Al desconectar una pantalla, la app no se cierra, el operador sigue respondiendo y las demás salidas no cambian |
| CA-06 | Al reconectar la pantalla, su salida vuelve a mostrar lo que está en vivo sin reiniciar la app |
| CA-07 | Abrir o cerrar una salida no le quita el teclado a la ventana del operador |
| CA-08 | Con una sola pantalla, la salida no tapa la ventana del operador |
| CA-09 | Tras abrir y cerrar una salida 50 veces, la memoria se estabiliza |
| CA-10 | Todo lo anterior se cumple en una Mac con Intel y en una con Apple Silicon, en modo release, con el reparto de pantallas indicado en Verificación |

## Verificación

Estos criterios dependen de pantallas físicas, así que se comprueban a mano con una lista de pasos y el resultado se anota en esta spec. CA-04 y CA-09 se miden con instrumentación en el prototipo.

El prototipo se desarrolla y se compila en la Mac con M1, como app universal en modo release. Esa misma compilación se copia a la Mac con Intel, donde se repite la lista de pasos completa. La Mac con Intel necesita macOS 12 o superior; no necesita Flutter ni Xcode.

La Mac con M1 admite oficialmente una sola pantalla externa. Por eso las pruebas se reparten así:

| Prueba | M1 | Intel |
|---|---|---|
| Una salida externa: todos los criterios salvo CA-03 | Sí | Sí |
| Dos salidas externas a la vez: CA-03 y la parte de CA-05 sobre las demás salidas | No | Sí, si el modelo las admite |

Dos salidas externas quedan sin comprobar en Apple Silicon. El ADR debe registrarlo.

Es una excepción al paso de tests que fallan del ciclo por feature. Vale solo para esta spec, porque su código se descarta.

## Decisión al terminar

- Si se cumplen todos los criterios, un ADR adopta `multiview_desktop`.
- Si falla alguno sin solución razonable, se repite la prueba con `desktop_multi_window` y el ADR compara ambos.
- El prototipo se elimina después del ADR. Su código no pasa a `packages/display`.

## Fuera de alcance

- Estructura definitiva de paquetes, motor de proyección y base de datos.
- Diseño visual, ajuste automático del texto, imágenes y temas.
- Windows y Linux.

## Lista de pasos

1. Abrir el prototipo sin pantallas externas y pulsar "Abrir salida": aparece una ventana pequeña detrás del operador (CA-08).
2. Conectar una pantalla externa: aparece en la lista con su nombre y resolución (CA-01).
3. Abrir su salida: la cubre completa, sin bordes, barra de menú ni Dock (CA-02).
4. Sin hacer clic en ningún sitio, pulsar flecha abajo: cambia la línea y sube el contador de teclas (CA-07).
5. Pulsar "Medir 100 cambios" y anotar el resultado (CA-04).
6. Desconectar el cable: la app sigue abierta y responde a clics y flechas (CA-05).
7. Cambiar de línea y reconectar: la salida vuelve sola con la línea actual (CA-06).
8. Pulsar "50 ciclos" en la pantalla externa y anotar el resultado (CA-09).
9. Con dos pantallas externas, abrir ambas salidas y repetir los pasos 4 a 7 (CA-03, CA-05).

## Resultados

Mediciones automáticas en la Mac con M1, sin pantalla externa, en modo release, el 2026-12-29:

| Criterio | Resultado parcial |
|---|---|
| CA-04 | 100 de 100 cambios en menos de 100 ms. Mediana 15,9 ms, máximo 18,2 ms. Se mide hasta que la app termina de dibujar; no incluye el retraso del monitor o proyector |
| CA-09 | 132, 138, 138, 136, 140 y 137 MB, medidos cada 10 ciclos |

En la Mac con M1 y un monitor externo PA278QV de 2560×1440, en modo release, el 2026-12-29:

| Criterio | Resultado |
|---|---|
| CA-01 | Cumple. Lista ambas pantallas con nombre y resolución |
| CA-02 | La ventana mide 2560×1440, igual que el monitor, y está por encima de la barra de menú. Prueba manual correcta |
| CA-04 | Cumple. 100 de 100 cambios en menos de 100 ms. Mediana 6,1 ms, máximo 12,7 ms |
| CA-05, CA-06 | Prueba manual correcta con una salida |
| CA-07 | Falló en la primera prueba manual y se corrigió. Con teclas simuladas en una compilación de depuración, el 5 y las flechas responden al abrir y al cerrar la salida. Prueba manual correcta |
| CA-09 | Cumple. 145, 146, 148, 120, 133 y 130 MB, medidos cada 10 ciclos |

Falta toda la lista de pasos en la Intel, incluidas las dos salidas a la vez. Se hará en la prueba general del MVP.

Limitaciones de `multiview_desktop` 2.1.0 en macOS, resueltas en el prototipo con código nativo (`OutputPlacer.swift`):

- Al mostrar una ventana le da el foco del teclado.
- Al abrir una ventana, el foco interno de Flutter salta a ella aunque macOS deje el teclado en el operador. Las flechas y los números dejan de responder. El prototipo guarda el foco del operador y se lo devuelve (`spike_controller.dart`).
- Su opción "siempre encima" no cubre la barra de menú.
- No cierra ventanas sin botón de cierre: `closeWindow` queda esperando.
- Solo avisa cuando cambia la cantidad de pantallas, no cuando cambia su resolución.
