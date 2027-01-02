# 051 - La animación de la canción sobre una imagen

Estado: **terminada**. El equipo la dio por cerrada el 2027-01-01. Aprobada e implementada el 2027-01-01, con los tests relacionados en verde. CA-09 se revisa en la iMac.

Continúa la spec 050, que obliga a elegir entre animación e imagen.

## Problema

La animación de una canción pinta su propio degradado. Si el fondo general es una imagen, la tapa, y no hay forma de ver Barras, Onda, Círculo o Espejo sobre una imagen.

## Comportamiento

- La animación se dibuja siempre encima de un fondo, sin taparlo.
- En **Animación**, debajo de las cuatro tarjetas, se elige qué va **Detrás**:
  - **Fondo general** (por defecto): lo que esté elegido en ese momento, sea un color, una imagen o varias.
  - **Elegir imágenes:** una o varias que cambian, de la misma carpeta que Media.
- Las tarjetas muestran la animación sobre el fondo elegido.
- Sobre una imagen, la letra conserva el degradado que se ajusta en cada pantalla y su sombra. El degradado va entre la imagen y la animación, para que la animación no se apague.
- Los colores de la animación son los del último color elegido, como hoy.
- El cambio de una imagen a otra no reinicia ni detiene la animación.
- Media y Ninguno siguen igual.

## Criterios

- CA-01: con el fondo general en color, la canción se ve como hoy.
- CA-02: con el fondo general en imagen, se ven la imagen y la animación a la vez.
- CA-03: una canción puede llevar sus imágenes y una animación encima, y se guardan juntas.
- CA-04: al cambiar la imagen, la animación sigue al mismo compás.
- CA-05: la letra se lee, con contraste de 4,5 a 1, también sobre una imagen clara y con el degradado completo.
- CA-06: lo ya guardado con la spec 050 se abre sin perder nada.
- CA-07: si una imagen no se puede abrir, la animación sigue sobre el fondo general y se avisa.
- CA-08: se elige con el teclado y cabe en la ventana más pequeña.
- CA-09: funciona igual en la versión para High Sierra.

## Límite

Termina cuando una canción se proyecta con una imagen y su animación encima.

## Fuera de alcance

- Las once animaciones de ocasión, como confeti: ya van sobre imágenes (spec 042).
- Seguir el micrófono, GIF y video.
- Elegir los colores de la animación a mano.

## Decisiones técnicas

- No cambia las tablas: el fondo de la canción se guarda en JSON y suma un dato opcional.
