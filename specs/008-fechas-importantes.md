# 008 - Fechas importantes

Estado: **aplazada el 2026-12-30, hasta que la app tenga autenticación**

Los cumpleaños son datos de personas, y no se guardan sin autenticación. Cuando exista, llegará una notificación que permita proyectar un mensaje de feliz cumpleaños con el nombre de la persona. Lo que sigue es el borrador anterior a esa decisión: no se implementa y habrá que reescribirlo.

Usa el número que estaba reservado para las fechas. Se apoya en el paso Anuncios de la spec 026.

## Problema

Los cumpleaños, aniversarios y eventos de la iglesia dependen de que alguien los recuerde a tiempo. Si nadie avisa antes del culto, no se anuncian. Y cada año hay que volver a escribir lo mismo.

## Comportamiento

### Recordatorio

- Mi servicio muestra una franja debajo de su encabezado, en todos los pasos. Como la app abre ahí, se ve al empezar.
- Anuncia las fechas de hoy y de los próximos 7 días, de la más cercana a la más lejana: «Hoy: cumpleaños de María · y 2 más».
- Si no hay fechas cercanas, solo queda el botón «Fechas importantes».
- Un clic en la franja o en el botón abre la ventana de fechas.
- Es solo para el operador. Nunca sale en la pantalla ni cambia lo que está en vivo.

### Ventana de fechas

- Tres grupos: **Próximos 7 días**, **Más adelante** y **Pasadas**. Un grupo vacío no se muestra.
- Cada fila lleva el ícono del tipo, el nombre, el día («Hoy», «Mañana» o «sábado 9 de enero») y sus botones: «Crear anuncio», editar y borrar.
- Las fechas que se repiten nunca pasan: al terminar su día, muestran la del año siguiente.
- Un evento que no se repite queda en Pasadas desde el día siguiente. No se borra solo.
- Borrar pide confirmación. No borra los anuncios ya creados.
- Sin fechas guardadas: «Aún no hay fechas. Agrega la primera.»

### Agregar y editar

- Campos: tipo, nombre, fecha y «Se repite cada año».
- Tipos: Cumpleaños (por defecto), Aniversario y Evento.
- Cumpleaños y Aniversario empiezan con la repetición activada; Evento, desactivada. Se puede cambiar.
- Si se repite, la fecha es día y mes: `09/01`. Si no, lleva año: `09/01/2027`.
- El 29 de febrero se recuerda el 28 en los años que no son bisiestos.
- No se guarda sin nombre, con una fecha imposible, ni repetida: mismo tipo, nombre y fecha. El formulario dice qué falta y conserva lo escrito.

### Crear un anuncio

- «Crear anuncio» muestra el texto ya escrito, que se puede cambiar, y el botón «Agregar a Mi servicio».

| Tipo de fecha | Texto propuesto | Tipo de anuncio |
|---|---|---|
| Cumpleaños | ¡Feliz cumpleaños, María! | Cumpleaños, con confeti |
| Aniversario | ¡Feliz aniversario, Ana y Luis! | Aviso |
| Evento | Vigilia: viernes 8 de enero | Aviso |

- Al agregarlo aparece en el paso Anuncios. No se proyecta: el operador lo hace desde ahí, como con cualquier otro.
- Valen las reglas de siempre: no se agregan vacíos ni repetidos, y al finalizar el servicio se quita.
- Cambiar o borrar la fecha después no cambia el anuncio.

### Finalizar el servicio

Las fechas no son parte del servicio. Finalizarlo o recuperarlo no las toca.

### Accesibilidad

- La ventana se usa completa con Tab, Enter y Espacio, con foco visible. Escape la cierra, y pide confirmación si hay cambios sin guardar.
- No agrega comandos de teclado.
- Los botones que solo tienen ícono llevan nombre y ayuda.

## Criterios

- CA-01: una fecha guardada sigue ahí, con todos sus datos, al cerrar y abrir la app.
- CA-02: la franja muestra las fechas de hoy a 7 días, en orden. Una a 8 días no sale.
- CA-03: en diciembre, la franja incluye las fechas de los primeros días de enero.
- CA-04: una fecha que se repite muestra la del año siguiente cuando pasa su día.
- CA-05: el 29 de febrero se recuerda el 28 en los años que no son bisiestos.
- CA-06: un evento que no se repite pasa a Pasadas al día siguiente y no se borra.
- CA-07: no se guarda sin nombre, con una fecha imposible ni repetida, y el formulario dice qué falta.
- CA-08: cada tipo propone su texto y crea el tipo de anuncio de la tabla.
- CA-09: el texto propuesto se puede cambiar antes de agregarlo, y se agrega como quedó.
- CA-10: el anuncio aparece en el paso Anuncios. Uno repetido no se agrega y se avisa.
- CA-11: abrir la ventana, guardar, borrar o crear un anuncio no cambia lo que está en vivo.
- CA-12: borrar pide confirmación y conserva los anuncios ya creados.
- CA-13: finalizar y recuperar el servicio no cambia las fechas.
- CA-14: el recorrido se completa solo con el teclado, y las teclas no proyectan mientras la ventana está abierta.
- CA-15: actualizar la app conserva las canciones, los anuncios y el servicio.
- CA-16: si las fechas no se pueden leer, la app abre y proyecta igual, y la ventana lo avisa.

## Límite

Termina cuando una fecha guardada se recuerda al abrir la app y se convierte en un anuncio de Mi servicio.

## Fuera de alcance

- Notificaciones, calendarios externos e importar listas.
- Edad o años cumplidos.
- Repeticiones que no sean anuales.
- Elegir cuántos días antes avisa.
- Un tipo de anuncio o una animación para aniversarios y eventos.
- La nieve de Navidad.

## Decisiones técnicas

- Módulo `important_dates` en `core`, con `ImportantDate`, su tipo y el cálculo de la próxima ocurrencia. La fecha actual llega como parámetro.
- Puerto `ImportantDateRepository`, implementado con Drift.
- `important_dates` no importa `announcements`. El paso de fecha a anuncio se hace en `presenter`, con la misma función que usa el paso Anuncios.
- Base de datos, versión 6: una tabla nueva. Las demás no cambian.
- Sin dependencias nuevas.

## Tests que cambian

Ninguno previsto. Si al implementar alguno choca, se consulta antes de tocarlo.

## Por decidir

Lo escrito arriba usa la primera opción de cada una.

1. **Dónde viven:** en una ventana que se abre desde Mi servicio, o en una pestaña propia. La ventana evita una séptima pestaña para algo que se usa poco.
2. **Cuándo avisa:** hoy y los próximos 7 días, o también los 7 anteriores, para felicitar el domingo a quien cumplió entre semana.
