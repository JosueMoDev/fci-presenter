# 032 - Moverse entre controles con las flechas

Estado: **terminada**. Aprobada el 2026-12-31 y probada por el equipo el 2026-12-31. En la iMac con High Sierra se revisa en el ensayo de la spec 030.

Completa la etapa 5 de `docs/accesibilidad.md`, después de la spec 031.

## Problema

`Tab` recorre los controles de uno en uno. En una pantalla con muchos botones, llegar a uno que está arriba, abajo o al otro lado toma demasiadas pulsaciones.

## Comportamiento

- `⇧` y una flecha llevan el foco al control más cercano en esa dirección: arriba, abajo, izquierda o derecha.
- Las flechas solas siguen siendo para proyectar.
- Sirve para todos los controles a los que llega `Tab`, y pasa de una zona a otra: pestañas, contenido y panel izquierdo.
- Si no hay nada en esa dirección, el foco se queda donde está.
- Sin ningún control con foco, la primera pulsación va a la pestaña abierta.
- Mantener presionado sigue avanzando.
- En un campo con texto, `⇧` y las flechas seleccionan texto, como siempre. En uno vacío, mueven el foco.
- En las ventanas funciona igual y no sale de ellas.
- Moverse nunca cambia lo que está en vivo.

## Criterios

- CA-01: `⇧` y cada flecha llevan al control más cercano en esa dirección.
- CA-02: se pasa entre las pestañas, el contenido y el panel izquierdo.
- CA-03: en el borde de la pantalla, el foco no se mueve ni se pierde.
- CA-04: sin foco, la primera pulsación va a la pestaña abierta.
- CA-05: en un campo con texto se selecciona texto y el foco no se mueve.
- CA-06: en una ventana, el foco no sale de ella.
- CA-07: moverse no cambia lo que está en vivo, y las flechas solas siguen proyectando.
- CA-08: el control con foco queda a la vista.
- CA-09: las teclas de las specs anteriores funcionan igual, y lo mismo en High Sierra.

## Límite

Termina cuando se puede ir a cualquier control en las cuatro direcciones.

## Fuera de alcance

- Cambiar lo que hacen las flechas solas, `⌘` y flechas, o `⌥` y flechas.

## Decisiones técnicas

- Hoy `⇧` y una flecha proyectan igual que la flecha sola, sin que ninguna spec lo pida. Dejan de hacerlo.
- Sin cambios en `core`, en la base de datos ni en las dependencias.
- La tecla se agrega a la ayuda y a `docs/accesibilidad.md`.
