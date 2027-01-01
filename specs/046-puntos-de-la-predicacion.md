# 046 - Puntos de la predicación

Estado: **terminada**. Aprobada e implementada el 2027-01-01, con los tests en verde. El equipo la dio por cerrada el 2027-01-01. Un punto a la vez, explicación opcional, los escribe el operador, y los versículos enlazados quedan para después. En la iMac con High Sierra se revisa en el ensayo de la spec 030. La spec 053 cambió cómo se escriben y se proyectan.

## Problema

Muchos predicadores guían su mensaje por puntos: punto 1, punto 2. Hoy la app solo muestra el tema, quién predica y los versículos. Para proyectar un punto hay que escribirlo como anuncio, en otro paso y sin orden.

## Comportamiento propuesto

### Escribir

- Los escribe el operador. Van en el paso **Predicación** de Mi servicio, debajo del tema y quién predica.
- Es un editor sencillo: se escribe un punto y Enter lo suma a la lista. También se puede pegar un texto, y cada renglón queda como un punto.
- Cada punto puede llevar debajo un texto corto que lo explica. Es opcional.
- Se corrigen, se quitan y se reordenan arrastrando. Se numeran solos, y el número cambia al reordenar.
- Agregar o corregir un punto no lo proyecta. Si se corrige el que está en vivo, la pantalla sigue igual hasta detenerlo y proyectarlo de nuevo, y las flechas siguen la lista corregida.

### Proyectar

- Cada punto tiene su botón Proyectar. Las flechas pasan al siguiente y al anterior, como las líneas de una canción.
- En pantalla sale un punto a la vez: «Punto 1» pequeño arriba y el texto grande abajo. Si tiene explicación, va debajo, más pequeña.
- Usa la letra, el fondo y el tamaño que ya están elegidos.
- Entre un punto y otro se puede proyectar un versículo. Al volver a los puntos, se ve cuál fue el último proyectado.

### Guardar

- Duran lo que dura el servicio: siguen al cerrar y abrir la app, se van al finalizarlo y vuelven al recuperar el anterior.

## Criterios

- CA-01: se agregan, corrigen, quitan y reordenan puntos en el paso Predicación, con el ratón y con el teclado.
- CA-02: al pegar varios renglones, cada uno queda como un punto, sin los números o viñetas que traía.
- CA-03: la numeración sigue el orden de la lista.
- CA-04: escribir, corregir o mover puntos no cambia lo que está en vivo.
- CA-05: un clic proyecta un punto y las flechas pasan a los demás.
- CA-06: un punto largo se lee completo en la pantalla, sin cortarse.
- CA-07: se puede proyectar un versículo entre dos puntos y continuar desde donde se iba.
- CA-08: los puntos siguen al reabrir la app, se van al finalizar y vuelven al recuperar el anterior.
- CA-09: sin puntos, el paso Predicación funciona como hoy.
- CA-10: funciona igual en la versión para High Sierra.
- CA-11: un punto con explicación la muestra debajo, más pequeña; sin ella, no queda un espacio vacío.

## Límite

Termina cuando el operador puede escribir los puntos de una predicación y proyectarlos uno por uno.

## Fuera de alcance

- Editor con formatos: negritas, colores, tamaños o imágenes por punto.
- Enlazar un versículo a un punto. Queda para después.
- Que el predicador los envíe desde otro dispositivo.
- Notas privadas para quien predica, que no salen en pantalla.
- Guardar predicaciones para usarlas en otro culto.
- Importar desde Word o PowerPoint. Un PDF ya se puede proyectar desde Archivos.

## Decisiones técnicas

- Un punto es un fragmento de un contenido proyectable, igual que la línea de una canción. El motor de proyección no cambia.
- Necesita guardar los puntos con el servicio, así que lleva la migración 8 de la base.
