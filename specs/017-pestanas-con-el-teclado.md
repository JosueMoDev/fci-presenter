# 017 - Pestañas con el teclado

Estado: **terminada, probada en la app real el 2026-12-30**

Primera etapa de `docs/accesibilidad.md`.

## Problema

Para cambiar de pestaña hay que usar el ratón. Es el primer obstáculo para operar la app solo con el teclado.

## Comportamiento

- `⌘→` pasa a la pestaña siguiente y `⌘←` a la anterior, en el orden en que se ven.
- Da la vuelta: después de Ajustes sigue Música, y antes de Música está Ajustes.
- Cada pulsación avanza una sola pestaña, aunque se deje la tecla presionada.
- La pestaña conserva lo que tenía abierto, igual que con un clic.
- Lo que está en vivo no cambia. Al llegar, las flechas solas, los números y `T` funcionan como siempre.
- Si había un número a medio escribir, se cancela.
- En un campo con texto, `⌘←` y `⌘→` llevan el cursor al inicio o al final, como en cualquier app de Mac. En un campo vacío cambian de pestaña.
- Con una ventana abierta no cambian de pestaña.
- Salir de Ajustes sin aplicar descarta los cambios, igual que con un clic.

## Criterios

- CA-01: `⌘→` y `⌘←` recorren las seis pestañas en orden.
- CA-02: en los extremos dan la vuelta.
- CA-03: dejar la tecla presionada avanza una sola pestaña.
- CA-04: cambiar de pestaña no cambia lo que está en vivo, y después las flechas solas lo siguen moviendo.
- CA-05: al volver a una pestaña sigue abierto lo que tenía.
- CA-06: en un buscador con texto mueven el cursor y no cambian de pestaña.
- CA-07: en un buscador vacío cambian de pestaña, y el teclado no queda escribiendo en otro campo.
- CA-08: con una ventana abierta no cambian de pestaña.
- CA-09: un número a medio escribir se cancela y no proyecta nada en la pestaña nueva.

## Límite

Termina cuando se puede llegar a cualquiera de las seis pestañas con `⌘←` y `⌘→` sin afectar lo que está en vivo.

## Fuera de alcance

- Moverse dentro de cada pestaña: listas, botones y formularios. Son las etapas siguientes.
- Ir directo a una pestaña con un número, como `⌘1`.
- Personalizar los comandos.
