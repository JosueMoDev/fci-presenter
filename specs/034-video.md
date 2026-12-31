# 034 - Proyectar video

Estado: **borrador**. Se completa con el resultado de la prueba técnica.

Segunda parte de «proyectar archivos», después de la spec 033.

## Problema

Para poner un video hay que salir de la app, buscarlo, abrir el reproductor de la Mac y llevarlo a pantalla completa, a la vista de todos.

## Comportamiento

- El video se arrastra igual que los archivos de la spec 033, y soltarlo no lo proyecta.
- Al proyectarlo se ve a pantalla completa, sin controles encima. Los controles solo están en el panel.
- Se puede reproducir, pausar, adelantar, atrasar, ir a cualquier punto y volver al inicio. También subir, bajar o quitar el volumen.
- El panel muestra el video, el tiempo que lleva y el que falta.
- El sonido sale una sola vez, por la salida de audio de la computadora, aunque haya varias pantallas.
- Al terminar queda solo el fondo.

## Prueba técnica

Antes de aprobar esta spec, una prueba en `spikes/` responde:

- Si el mismo video se ve fluido en dos pantallas a la vez, y sin desfase.
- Qué librería sirve en Mac, Windows y Linux con la ventana de `multiview_desktop`.
- Qué formatos abre cada versión. Importan los videos de iPhone, que suelen venir en HEVC.
- Si la iMac con High Sierra reproduce 1080p sin saltos.

## Por decidir

- Qué hacer con un video que esa computadora no puede abrir: avisar al agregarlo o convertirlo.
