# 038 - Temporizador y cronómetro

Estado: **terminada**. Aprobada el 2026-12-31 y probada por el equipo en la app. La spec 039 le agrega el tiempo exacto y la chicharra.

## Problema

Para avisar cuánto falta para empezar, o cuánto lleva una participación, hay que usar otra app y otra ventana. Eso quita de la pantalla lo que se estaba proyectando.

## Comportamiento

Debajo de «Fondo de proyección», en el panel izquierdo, hay una tarjeta con el tiempo. Está a la vista en todas las pestañas.

### La tarjeta

- Un selector: **Temporizador**, que cuenta hacia atrás, o **Cronómetro**, que cuenta hacia adelante.
- Una regla de 0 a 60 minutos, con una marca por minuto y un triángulo en el tiempo actual.
- El tiempo en grande, `08:23`. Desde una hora, `1:00:00`.
- El botón **Iniciar**, que pasa a **Pausar** y **Seguir**, y una **X** que lo termina.

### Elegir el tiempo

- En Temporizador, se elige de 1 a 60 minutos con un clic en la regla, arrastrando el triángulo o con `←` y `→` cuando la regla tiene el foco. Al inicio marca 5 minutos, y recuerda el último elegido.
- En Cronómetro la regla no se toca: solo muestra lo que lleva. Después de 60 minutos queda llena y el tiempo sigue.
- Con el tiempo corriendo o en pausa no se cambia de uno a otro ni se eligen minutos. Primero se termina con la X.

### Proyectar

- Iniciar lo pone en vivo: los números grandes, sobre el fondo elegido. Si ninguna pantalla está proyectando, pregunta en cuál, como en Mi servicio (spec 037).
- Con dos o más pantallas proyectando, un botón «Proyectar en…» lo manda a una sola, por ejemplo la del pastor (spec 029).
- Es uno solo a la vez.
- Si se proyecta otra cosa, el tiempo sigue corriendo en la tarjeta y aparece un botón Proyectar, para devolverlo a las pantallas. Nunca vuelve solo.
- Limpiar y Solo fondo lo quitan de las pantallas, como a cualquier contenido, y no lo detienen.
- Pausar deja el número quieto en la pantalla.
- La X lo termina. Si estaba en vivo, queda solo el fondo; si había otra cosa en vivo, no cambia.

### Al llegar a cero

- El temporizador se queda en `00:00`, en la pantalla y en la tarjeta, hasta que el operador lo quite. No suena.

### Al cerrar la app

- El tiempo no se recupera: al volver a abrir, la tarjeta está lista para iniciar y no hay un número detenido en vivo.

## Criterios

- CA-01: el temporizador llega a cero en el tiempo elegido y el cronómetro avanza un segundo por segundo. Tras una hora no se desvían más de un segundo.
- CA-02: los minutos se eligen con clic, arrastrando y con el teclado, de 1 a 60. El último elegido sigue al reabrir la app.
- CA-03: elegir el tiempo o cambiar el selector no proyecta nada.
- CA-04: Iniciar lo pone en vivo. Sin pantallas proyectando, pregunta en cuál, y cancelar no inicia nada.
- CA-05: Pausar y Seguir continúan desde el mismo segundo.
- CA-06: al proyectar otra cosa el tiempo sigue, y nunca reemplaza lo que está en vivo.
- CA-07: Limpiar y Solo fondo no lo detienen. Después se puede volver a proyectar con el tiempo al día.
- CA-08: la X lo termina y solo quita de las pantallas el tiempo.
- CA-09: al llegar a cero queda `00:00`, sin números negativos.
- CA-10: en una sola pantalla, el tiempo avanza ahí y las demás no cambian.
- CA-11: todas las pantallas y la tarjeta muestran el mismo segundo. Los números no saltan de lugar ni de tamaño al cambiar.
- CA-12: al reabrir la app no queda un tiempo detenido en vivo.
- CA-13: todo se puede hacer con el teclado. El lector dice el tiempo al enfocarlo, sin anunciar cada segundo.
- CA-14: la tarjeta cabe en una ventana de 800 × 700, con un video en vivo y sin tapar los controles.
- CA-15: funciona igual en la versión para High Sierra, sin trabar la proyección.

## Límite

Termina cuando el operador proyecta una cuenta regresiva o un cronómetro, y lo quita, sin salir de la app.

## Fuera de alcance

- Elegir segundos, o más de 60 minutos en el temporizador.
- Sonidos, avisos de color y mensajes junto al tiempo.
- La hora del día, empezar a una hora fija o proyectar algo solo al terminar.
- Mostrar el tiempo encima de una canción, un video u otro contenido.
- Guardar varios tiempos o agregarlos a Mi servicio.

## Decisiones técnicas

- El tiempo es un `ProjectableContent` con un solo fragmento. Cada segundo se cambia su texto con `Replace`; el motor no cambia.
- La cuenta sale del reloj de la computadora, no de sumar segundos, para que no se atrase si la app está ocupada.
- Las cuentas viven en `core`, sin Flutter. El panel lleva el reloj y las salidas solo dibujan.
- Sin dependencias ni tablas nuevas.
