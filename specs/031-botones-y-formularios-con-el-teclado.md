# 031 - Botones y formularios con el teclado

Estado: **terminada**. Aprobada el 2026-12-30 y probada por el equipo el 2026-12-31. En la iMac con High Sierra se revisa en el ensayo de la spec 030.

Etapa 5 de `docs/accesibilidad.md`.

## Problema

- Buscar, abrir y proyectar ya se hace con el teclado, pero lo demás depende del ratón: encender una pantalla, cambiar el fondo, editar o duplicar, y toda la pestaña Ajustes.
- `Tab` ya mueve el foco en parte, pero no siempre se ve dónde está ni sigue un orden previsto.

## Comportamiento

### Moverse

- `Tab` pasa al control siguiente y `⇧Tab` al anterior. Sigue el orden en que se lee la pantalla: pestañas, contenido de la pestaña y panel izquierdo.
- Se llega a todo lo que responde a un clic, salvo lo que ya tiene sus teclas: las líneas, los versículos y las filas de las listas. De esas filas, `Tab` sí llega a sus botones.
- Un control desactivado se salta.
- Moverse con `Tab` nunca cambia lo que está en vivo.

### Ver dónde se está

- El control con foco lleva un borde de un mismo color en toda la app, en ambos temas.
- Se distingue de lo elegido, de la marca de las listas y de «En vivo». Un control puede tener varios a la vez.
- Siempre queda a la vista: si está fuera, el contenido se desplaza.
- El borde sale al usar el teclado, no al hacer clic.

### Usarlo

- Enter y Espacio hacen lo mismo que un clic en el control con foco.
- Las flechas y los números siguen siendo para proyectar, también con el foco en un botón del panel.
- Con un número a medio escribir, Enter es para el número, aunque haya un botón con foco.
- Mantener presionado Enter o Espacio actúa una sola vez.
- Escape quita el foco del control y no hace nada más.

### Formularios y ventanas

- En un formulario, `Tab` pasa al campo siguiente, y después del último a Guardar y Cancelar. No escribe un tabulador en la letra.
- En una ventana, `Tab` da la vuelta dentro de ella y no sale al panel.
- Al cerrar una ventana, el foco vuelve al control que la abrió. Si ya no existe, vuelve al panel.
- Las barras de tamaño y degradado se mueven con las flechas dentro de su ventana, como hoy.

## Criterios

- CA-01: con `Tab` se recorren todos los controles de cada pestaña y del panel, en orden de lectura, y `⇧Tab` hace el camino inverso.
- CA-02: recorrer todo con `Tab` no cambia lo que está en vivo ni ninguna pantalla.
- CA-03: el control con foco siempre se ve y queda a la vista, en el tema claro y en el oscuro.
- CA-04: foco, elegido, marca y «En vivo» se distinguen entre sí.
- CA-05: Enter y Espacio hacen lo mismo que un clic, una sola vez por pulsación.
- CA-06: con el foco en un botón, las flechas y los números siguen proyectando.
- CA-07: con un número a medio escribir, Enter proyecta esa línea y no activa el botón.
- CA-08: Escape quita el foco sin cambiar nada más.
- CA-09: se crea y se guarda una canción y un anuncio solo con `Tab`, el texto y Enter.
- CA-10: en una ventana, `Tab` no sale de ella, y al cerrarla el foco vuelve a donde estaba.
- CA-11: sin ratón se enciende y se apaga una pantalla, se cambia el fondo y se cambian todos los Ajustes.
- CA-12: un clic no muestra el borde del foco.
- CA-13: las teclas de las specs anteriores funcionan igual.
- CA-14: lo mismo se cumple en la versión para High Sierra.

## Límite

Termina cuando todo lo que hoy se hace con un clic se puede hacer sin ratón.

## Fuera de alcance

- Nombres para VoiceOver y contraste del texto: etapa 7.
- La ventana del sistema para elegir carpetas o imágenes, que ya se maneja con el teclado de macOS.
- Comandos nuevos con `⌘` o `⌥`.

## Decisiones técnicas

- El borde se define una sola vez en `design_system` y se dibuja en un solo lugar, encima de toda la app. Así lo tienen también los controles que no son botones.
- Sin cambios en `core`, en la base de datos ni en las dependencias.
- `Tab`, `⇧Tab` y Espacio se agregan a la ayuda y a `docs/accesibilidad.md`.

## Tests que cambian

Ninguno previsto. Si al implementar alguno choca, se consulta antes de tocarlo.

## Decidido al aprobar

- Mi servicio se reordena con `⌥↓` y `⌥↑`, sin un botón aparte.
