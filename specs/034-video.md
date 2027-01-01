# 034 - Proyectar video

Estado: **terminada**. Aprobada el 2026-12-31, después de probar el prototipo `spikes/video` en la Mac y en la iMac con High Sierra. El equipo la probó en la app y funciona.

Segunda parte de «proyectar archivos», después de la spec 033.

## Problema

Para poner un video hay que salir de la app, buscarlo, abrir el reproductor de la Mac y llevarlo a pantalla completa, a la vista de todos.

## Comportamiento

### Agregar

- El video se arrastra o se elige igual que los archivos de la spec 033. Agregarlo no lo proyecta.
- Cada video queda en su propia tarjeta, con su ícono y su nombre, aunque se agreguen varios juntos.
- La app comprueba que se puede abrir al agregarlo, no al proyectarlo.

### Proyectar

- **Reproducir** lo pone en vivo desde el inicio. Se ve completo, sobre negro y sin controles encima.
- Mientras hay un video en vivo, el panel de las pantallas muestra el video, el tiempo que lleva, el que falta y los controles. Siguen a la vista al cambiar de pestaña.
- Se puede pausar, seguir, adelantar o atrasar 10 segundos, ir a cualquier punto, volver al inicio, y subir, bajar o quitar el volumen.
- Con el teclado: Espacio pausa y sigue, si ningún control tiene el foco. `←` y `→` atrasan y adelantan 10 segundos.
- El sonido sale una sola vez, por la salida de audio de la computadora, aunque haya varias pantallas.
- Al terminar queda solo el fondo en las pantallas que lo mostraban.
- Proyectar otra cosa, o Limpiar, lo detiene. «Solo fondo» lo pausa, y al devolverlo sigue.
- Solo hay un video en vivo a la vez. Si se proyecta otro, aunque sea en una sola pantalla, reemplaza al anterior.
- Si la app se cierra con un video en vivo, al abrirla no se reproduce solo.

### Videos que no se pueden abrir

- Una ventana lo dice y ofrece **OK**, que no lo agrega, y **Convertir para reproducir**.
- **Convertir para reproducir** solo aparece si esa computadora puede convertirlo. Un archivo dañado, o que no es un video, no lo ofrece.
- La conversión no detiene la proyección ni el panel, y se puede cancelar. Al terminar, el video aparece en el paso Archivos. El original no se toca.

### Seguridad

La app no puede asegurar que un archivo sea inofensivo; eso le toca al antivirus y al sistema. Lo que sí hace:

- Reconoce el tipo por su contenido, no por su nombre, y solo acepta video MP4 o MOV.
- Nunca ejecuta el archivo ni abre enlaces que traiga.
- Convierte en un proceso aparte, con tiempo límite, y comprueba el resultado antes de agregarlo.

## Criterios

- CA-01: un MP4 o MOV arrastrado o elegido queda como tarjeta, sin cambiar lo que está en vivo, y sigue ahí al reabrir la app o sin el original.
- CA-02: se proyecta completo, sin deformarse y sin controles, en las pantallas que siguen lo general o en la elegida con «Proyectar en…».
- CA-03: funcionan pausa, seguir, adelantar, atrasar, ir a un punto, volver al inicio y el volumen.
- CA-04: el panel muestra el video, el tiempo que lleva y el que falta.
- CA-05: el sonido sale una sola vez.
- CA-06: al terminar queda solo el fondo.
- CA-07: cambiar lo que está en vivo detiene el video, y nunca suenan dos.
- CA-08: un video que no se puede abrir no se agrega ni cambia lo que está en vivo, y una ventana lo dice.
- CA-09: donde se puede convertir, la conversión no bloquea el panel, se puede cancelar y agrega el resultado ya comprobado.
- CA-10: un archivo que no es MP4 o MOV por su contenido se rechaza, aunque su nombre lo diga.
- CA-11: todo se puede hacer sin ratón.
- CA-12: al recuperar la sesión, un video no se reproduce solo.
- CA-13: lo mismo se cumple en la versión para High Sierra, sin internet.

## Límite

Termina cuando un video se proyecta durante el culto, con sonido, sin salir de la app.

## Fuera de alcance

- Audio sin imagen, listas de reproducción y repetir en ciclo.
- Dos videos distintos a la vez.
- Recortar o editar un video, subtítulos, y videos de internet.
- Elegir otra salida de audio desde la app. Se elige en el sistema.
- Una miniatura con un cuadro del video.
- Windows y Linux: `video_player` no los cubre. Se decide al llegar a esa etapa (ADR 0004).

## Decisiones técnicas

- Un video es un `ProjectableContent` con un solo `Fragment`, que lleva el nombre de su archivo. El motor no cambia.
- `video_player` lo reproduce y `avconvert`, de macOS, lo convierte (ADR 0004).
- El video se copia por partes. Nunca se carga entero en memoria.
- En Mac, un solo reproductor alimenta a todas las pantallas. En Electron cada ventana tiene el suyo: las salidas van sin sonido y siguen al panel.
- En Electron las tarjetas de pantalla muestran un ícono en vez del video. El video se ve junto a los controles.
- En Mac no se ofrece convertir: `avconvert` abre los mismos formatos que la app.
