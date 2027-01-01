# ADR 0004 - Reproducir y convertir video

Estado: **aprobado el 2026-12-31**, después de probar `spikes/video` en la Mac y en la iMac con High Sierra.

## Contexto

La spec 034 necesita reproducir un video en varias pantallas a la vez, con un solo sonido, en Mac y en la versión para High Sierra. Flutter no reproduce video.

## Decisión

| Pieza | Versión | Para qué | Licencia |
|---|---|---|---|
| video_player | 2.14.1 | Reproducir, con AVFoundation en Mac y con el video del navegador en Electron | BSD |
| avconvert | incluida en macOS | Convertir a H.264 lo que Electron no abre | De macOS |

- `VideoClip`, en `presenter`, es la única puerta hacia la librería. El resto de la app no la conoce.
- `VideoConverter` es un puerto de `core`. Solo Electron lo implementa.
- En Electron, la ventana del operador manda su posición a las salidas cuatro veces por segundo. Una salida corrige su velocidad un 5 % si se aleja más de 25 ms, y salta si se aleja más de 300 ms.

## Alternativas

- **media_kit o fvp:** cubren también Windows y Linux y abren más formatos, pero agregan sus propios decodificadores a la app. No se probaron.
- **Incluir ffmpeg para convertir:** convierte casi todo, pero agrega un programa grande con su propia licencia y sus actualizaciones de seguridad.
- **Abrir el reproductor del sistema:** es lo que se quiere evitar.

## Consecuencias

- `video_player` no cubre Windows ni Linux. Al llegar a esa etapa se prueba `fvp`, que usa la misma interfaz.
- Qué formatos se abren depende del sistema. Por eso se comprueban al agregarlos.
- Electron entrega los videos por partes, con respuestas 206, para poder saltar a cualquier punto sin cargarlos enteros.
