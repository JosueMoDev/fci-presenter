# 047 - Saludo a las visitas

Estado: **terminada**. Aprobada e implementada el 2027-01-01, con los tests en verde. El equipo la dio por cerrada el 2027-01-01. Los nombres salen en grande, al final queda solo «¡Bienvenidos!», y vuelven al recuperar el servicio. En la iMac con High Sierra se revisa en el ensayo de la spec 030.

## Problema

En los cultos especiales llegan muchas personas nuevas, y la congregación acostumbra saludarlas a todas. Hoy sus nombres solo se pueden escribir en un anuncio común, que no se distingue de un aviso y se ve apretado si son muchos.

## Comportamiento propuesto

### Escribir

- En el paso **Anuncios** de Mi servicio hay un elemento fijo, **Bienvenidas y listas**, junto a «Ofrendas y diezmos».
- Al abrirlo hay un campo para escribir nombres. Enter suma cada uno a la lista. Se pueden pegar varios, uno por renglón o separados por comas.
- Los controles dicen «texto» y no «nombre», porque la lista puede servir para algo más que visitas (pedido por el equipo el 2027-01-01).
- Solo se escribe el nombre. Se pueden corregir y quitar. Se puede escribir una familia o un grupo: «Familia Pérez».
- Se pueden agregar nombres durante el culto, porque la gente sigue llegando.
- El mensaje de arriba es «¡Bienvenidos!» y se puede cambiar.

### En la pantalla

- Primero salen los nombres en grande, con el mensaje arriba. Hasta 9 nombres, de uno en uno. Con más, de tres en tres, uno debajo del otro. Nunca hay más de tres en estas pantallas (cambio pedido por el equipo el 2027-01-01, porque con todos juntos se leían poco).
- Al final queda solo el mensaje, en grande y sin nombres (decidido por el equipo el 2027-01-01; antes terminaba con la lista completa).
- En la tarjeta, **Pasar los textos** ofrece Automático o Manual. Al inicio está en Automático, y la elección se recuerda. Cambiarlo con los nombres en vivo se aplica de inmediato.
- En Automático pasan cada 3 segundos, y también con las flechas: la pantalla elegida dura sus 3 segundos y de ahí sigue. Se pausa y se reanuda desde el panel o con Espacio, como las imágenes de la spec 036. Al llegar al mensaje final, se queda en él.
- En Manual solo pasan con las flechas.
- Los nombres de una pantalla aparecen de forma suave, uno tras otro, y se quedan a la vista.
- Los nombres se reparten por igual: con 10, las pantallas llevan 2, 3, 2 y 3.
- Un nombre nunca se corta ni se divide entre dos pantallas.
- El estilo es elegante y sobrio. El confeti o los globos no salen solos: se suman con el botón de animaciones de siempre.

### Guardar

- Los nombres duran lo que dura el servicio: se van al finalizarlo y vuelven al recuperar el anterior, junto con los que se hayan escrito después. El mensaje se conserva.

## Criterios

- CA-01: se agregan nombres uno por uno o pegando varios, sin repetirlos.
- CA-02: se corrigen y se quitan, y agregar uno no cambia lo que está en vivo hasta detenerlo y proyectarlo de nuevo.
- CA-03: con 1, 5, 12 y 40 nombres, todos se leen completos y con un tamaño que se distingue desde atrás.
- CA-04: los nombres se reparten en varias pantallas, y las flechas pasan de una a otra.
- CA-05: los nombres aparecen de forma suave y, al terminar, todos quedan a la vista.
- CA-06: el texto se lee sobre cualquier fondo y con cualquier animación.
- CA-07: sin nombres, no se puede proyectar y se explica por qué.
- CA-08: los nombres siguen al reabrir la app, se van al finalizar y vuelven al recuperar el anterior. El mensaje se conserva.
- CA-09: funciona con fluidez en la versión para High Sierra.
- CA-10: los nombres salen en grande: de uno en uno hasta 9, y de tres en tres, uno debajo del otro, si son más. Al final queda solo el mensaje.
- CA-11: en Automático pasan solos cada 3 segundos, las flechas siguen funcionando, se pueden pausar y se quedan en la última pantalla.
- CA-12: un botón cambia entre Automático y Manual, también en vivo, y la elección sigue al reabrir la app y al finalizar.

## Límite

Termina cuando el operador puede escribir los nombres de las visitas y proyectarlos en un saludo distinto de un anuncio común.

## Fuera de alcance

- De dónde vienen o quién las invitó.
- Llevar un registro de visitas, con teléfonos o fechas.
- Fotos de las personas.
- Que las visitas se anoten solas desde su teléfono.

## Decisiones técnicas

- Necesita una disposición nueva en pantalla, además de la normal y la tarjeta inferior.
- Son nombres de personas: se guardan solo en esa computadora y no se envían a ningún lado.
- Los nombres del último servicio finalizado quedan guardados, para poder recuperarlo, hasta finalizar el siguiente.
- Guardar los nombres y el mensaje lleva la migración 9 de la base.
- No se fija una cantidad de visitas: se prueba de 1 a 40 nombres, y con más se reparten en varias pantallas.
