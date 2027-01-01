# 039 - Tiempo exacto y chicharra

Estado: **terminada**. Aprobada el 2026-12-31 y probada por el equipo en la app.

Mejora el temporizador de la spec 038. Reemplaza su límite de 60 minutos, el tiempo solo en minutos y la regla de que no suena.

## Problema

- La regla solo permite minutos completos, hasta 60. A veces hace falta 5:30 o una hora y media.
- Al terminar, quien no mira la pantalla no se entera.

## Comportamiento

### Tiempo exacto

- Con el temporizador sin iniciar, el tiempo de la tarjeta es un botón con un lápiz. Abre la ventana **Tiempo exacto**.
- Tiene tres ruedas: horas de 0 a 23, minutos y segundos de 0 a 59. Al abrir muestran el tiempo elegido.
- Cada rueda se gira con la rueda del ratón, el trackpad o arrastrando, o con un clic en un número vecino. Da la vuelta: después de 59 sigue 0.
- Con el teclado: `↓` y `↑` la giran, `←` y `→` o Tab pasan a otra, y también se escribe el número.
- **Listo** o Enter lo guardan. Cancelar o Escape no cambian nada. Con todo en cero, Listo no está disponible.
- Elegirlo no lo inicia ni proyecta nada. Se recuerda al reabrir la app.
- La regla sigue sirviendo para elegir minutos completos, hasta 60. Con más de una hora se ve llena.

### Chicharra

- Al llegar a `00:00` suena una chicharra, una sola vez, de unos dos segundos.
- Sale por el sonido de la computadora. Si está conectada a las bocinas, la oye toda la congregación.
- Un botón de campana en la tarjeta la pone en silencio o la vuelve a encender, también con el tiempo corriendo. En silencio, la campana se ve tachada. Al inicio está encendida, y se recuerda al reabrir la app. Ponerla en silencio mientras suena la calla.
- Suena aunque en las pantallas haya otra cosa. No baja, pausa ni cambia un video que esté sonando.
- La X la calla si está sonando. Pausar o terminar antes de cero no la hace sonar, y el cronómetro no la usa.
- Si no se puede reproducir, el temporizador sigue igual.

### Últimos 10 segundos

- Al llegar a `00:10`, los números del temporizador se ponen rojos en las pantallas y en la tarjeta. Siguen rojos en `00:00` y al pausar.
- Un borde oscuro difuminado los hace legibles sobre cualquier fondo.
- El cronómetro no cambia de color, ni el tiempo elegido antes de iniciar.

## Criterios

- CA-01: se puede elegir cualquier tiempo de 1 segundo a 23:59:59, y el temporizador dura exactamente eso.
- CA-02: las ruedas funcionan con el ratón, el trackpad, el teclado y escribiendo el número.
- CA-03: cancelar no cambia nada, y con todo en cero no se puede confirmar.
- CA-04: elegir un tiempo no cambia lo que está en vivo.
- CA-05: el tiempo elegido y la campana siguen al reabrir la app. Lo elegido antes de esta mejora se conserva.
- CA-06: la chicharra suena una sola vez al llegar a cero, y no suena si está apagada.
- CA-07: no suena al pausar, al terminar con la X ni en el cronómetro.
- CA-08: que suene, o que falle, no cambia las pantallas ni un video en vivo.
- CA-09: la ventana y la campana se usan con el teclado, y el lector dice qué rueda es y su valor.
- CA-10: funciona igual en la versión para High Sierra, sin internet.
- CA-11: de `00:10` a `00:00` el temporizador se ve rojo en las pantallas y en la tarjeta; antes, y en el cronómetro, no.

## Límite

Termina cuando un temporizador de cualquier duración avisa con un sonido al llegar a cero.

## Fuera de alcance

- Elegir otro sonido, su volumen o sonar antes de terminar.
- Repetir la chicharra hasta que alguien la apague.
- Elegir por qué bocina suena.

## Decisiones técnicas

- El sonido se genera para esta app y va incluido en ella: no usa grabaciones de terceros.
- Suena con `video_player`, que ya está en la app. Si en la prueba no sirve para sonido solo, se consulta antes de agregar otra librería.
- El tiempo exacto se guarda en segundos, junto a los demás ajustes. Elegir en la regla lo reemplaza.
