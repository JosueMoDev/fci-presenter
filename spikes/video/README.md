# Prueba de video

Prototipo desechable de la spec 034. Comprueba `video_player` 2.14.1 con Flutter 3.50.4, `multiview_desktop` y Electron 26.

```
tool/run.sh mac        # en esta Mac
tool/run.sh electron   # la versión para High Sierra, en esta Mac
tool/run.sh imac       # crea build/prueba-de-video.dmg para copiarlo a la iMac
```

La primera vez crea los videos en `muestras/`. Para probar uno propio, se copia en esa carpeta. Al abrir se examina sola, durante un minuto; después se usan los controles.

## Cómo funciona

- **Mac:** un solo reproductor y las dos salidas muestran la misma imagen. No puede haber desfase entre ellas.
- **Electron:** cada ventana tiene su reproductor. Las salidas van sin sonido y siguen al panel, que les dice su posición cuatro veces por segundo.

## Resultados

| Qué | Mac | Electron | iMac |
|---|---|---|---|
| H.264 1080p a 30 y 60 | Abre en 0,1 a 0,5 s y avanza a su velocidad | Abre en 0,2 s; pierde 10 de 429 cuadros en una salida, el resto ninguno | |
| HEVC 1080p y 4K | Abre en 0,13 s y avanza a su velocidad | Abre en 0,2 s; a 1080p60 pierde cerca del 2 %, a 4K ninguno | |
| Video vertical | Reconoce 1080 x 1920 | Reconoce 1080 x 1920 | |
| Dos salidas fluidas y sin desfase | Fluidas, a la vista | Fluidas, a la vista. Cada una va a unos 20 ms del panel; el peor momento, 195 ms | |
| Sonido una sola vez, a tiempo con la imagen | | | |
| Adelantar, atrasar y pausar | Salta en 0,15 a 0,3 s; pausa bien | Salta en 0,12 a 0,42 s; pausa bien | |
| Archivo dañado | Lo rechaza y dice que está dañado | Lo rechaza, con un mensaje poco claro | |

Medido el 2026-12-31 en una Mac con Apple Silicon. En la iMac el equipo lo probó y dice que funciona bien; no hay medidas. Que Electron abra HEVC aquí no asegura que lo abra en High Sierra: usa el decodificador del sistema.
