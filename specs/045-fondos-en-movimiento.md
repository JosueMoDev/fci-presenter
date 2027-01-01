# 045 - Fondos en movimiento para la alabanza

Estado: **terminada**. Aprobada e implementada el 2027-01-01, con los tests en verde. El equipo la dio por cerrada el 2027-01-01. La fluidez en la iMac (CA-11) se mide en el ensayo de la spec 030.

La spec 050 la reemplaza en parte: las animaciones son ahora Barras, Onda, Círculo y Espejo, se eligen en cada canción y ya no están en el fondo general. Siguen valiendo el ritmo, el compás y la lectura de la letra.

## Problema

Durante la alabanza el fondo está quieto. El equipo quiere fondos que se muevan siguiendo el ritmo de la música.

## Comportamiento

- En **Fondo de proyección**, junto a los colores y las imágenes, hay fondos en movimiento. Los dibuja la app: no son archivos, no se descargan y no usan Cloudinary.
- Para empezar son cuatro:
  - **Ondas:** líneas suaves que suben y bajan con cada pulso.
  - **Luces:** haces de luz de escenario que se abren y se cierran.
  - **Pulso:** círculos que nacen en el centro y crecen con cada pulso.
  - **Barras:** barras de ecualizador en la parte baja de la pantalla.
- El cuadro **Fondos en movimiento** pone Ondas y muestra los cuatro debajo. Se elige uno como cualquier otro fondo, y queda hasta elegir otro. Pasar de uno a otro conserva el ritmo.
- Usa los tonos del último color elegido: Morado, Noche o Atardecer.

### El ritmo

- El operador pulsa el botón **Ritmo** al compás de la música, cuatro veces o más. El fondo toma esa velocidad.
- Sin marcar nada, se mueve a un ritmo tranquilo.
- Volver a pulsar al compás lo corrige. El botón **Tranquilo** vuelve al ritmo tranquilo.

### Con cada canción

Pedido por el equipo el 2027-01-01.

- El botón **Con cada canción** hace que el fondo cambie solo al proyectar una canción distinta de la última. Empieza apagado.
- Cada cambio pasa al siguiente fondo en movimiento y al siguiente color, en orden, sin repetir hasta que salgan todos. En total son doce combinaciones.
- Pasar de línea, limpiar, o volver a la misma canción después de un versículo, no lo cambia.
- El dibujo y el color cambian con un fundido. El ritmo marcado se conserva hasta marcar otro.

### En la pantalla

- Va detrás del texto, que se lee siempre: el fondo se oscurece solo alrededor de la letra, y el resto conserva su color. No cambia la letra ni lo que está en vivo.
- El movimiento es suave: sin destellos ni parpadeos, que pueden hacer daño a personas con epilepsia fotosensible.
- Todas las pantallas que usan ese fondo van al mismo compás.
- Mientras un PDF, una foto o un video cubre la pantalla, se detiene para no gastar recursos.
- Si el sistema tiene activado reducir movimiento, se muestra quieto.
- Al reabrir la app vuelve el mismo fondo, con su color y su opción de cambiar con cada canción, y con el ritmo tranquilo.

## Criterios

- CA-01: los cuatro fondos se eligen desde Fondo de proyección, con el ratón y con el teclado.
- CA-02: elegir uno no cambia el texto en vivo ni deja la pantalla vacía.
- CA-03: cuatro pulsos al compás ajustan la velocidad.
- CA-04: un solo pulso, o pulsos muy separados, no cambian la velocidad.
- CA-05: el texto conserva un contraste mínimo de 4,5 a 1 en todo momento.
- CA-06: ningún fondo produce más de tres cambios fuertes de luz por segundo, aunque el ritmo sea rápido.
- CA-07: todas las salidas que lo usan van al mismo compás.
- CA-08: con un PDF, una foto o un video en pantalla, el movimiento se detiene.
- CA-09: con reducir movimiento, el fondo queda quieto.
- CA-10: el fondo elegido vuelve al reabrir la app.
- CA-11: en la iMac con High Sierra se mueve con fluidez y cambiar de línea sigue tardando menos de 100 ms de mediana.
- CA-12: con cada canción encendido, el fondo cambia al proyectar una canción distinta, y no al pasar de línea, limpiar ni volver a la misma.

## Límite

Termina cuando el operador elige un fondo en movimiento y lo ajusta al compás de la música.

## Fuera de alcance

- Escuchar la música con el micrófono para seguir el ritmo sola. Necesita permisos, detección del compás y pruebas con el ruido real del templo. Se puede evaluar después.
- Videos propios como fondo.
- Elegir un fondo fijo para cada canción, y guardar el ritmo de cada canción.
- Mezclarlos al azar con las imágenes de la spec 043.

## Decisiones técnicas

- Se dibujan con código, como las animaciones de la spec 042. No agregan dependencias ni archivos.
- Antes de hacer los cuatro se prueba uno en la iMac, porque es la computadora más lenta. Si no va fluido, se simplifica el dibujo.
