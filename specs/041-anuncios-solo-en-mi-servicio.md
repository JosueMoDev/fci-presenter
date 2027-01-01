# 041 - Anuncios solo en Mi servicio

Estado: **terminada**. Aprobada el 2026-12-31.

Reemplaza lo que dicen de los anuncios la spec 004 (pestaña, vigencia, archivados y duplicar) y la 026 (tipos, RF-7 y la parte de anuncios de RF-10).

## Problema

Los anuncios se escriben para un solo culto, pero la app los trata como una biblioteca: tienen su propia pestaña, vigencia y archivados. Hay dos lugares para lo mismo. Además, hay que elegir un tipo para cada uno, y el tipo solo sirve para ponerle una animación.

## Comportamiento

- La pestaña **Anuncios** desaparece. Quedan Música, Biblia, Mi servicio y Ajustes.
- Los anuncios se escriben, se proyectan y se quitan en el paso Anuncios de Mi servicio. Se escribe el texto, y **Agregar** o Enter lo suma a la lista.
- Se quitan los botones Aviso, Cumpleaños y Navidad. Todos los anuncios son iguales, con el mismo ícono, y ninguno trae animación. Las animaciones se ponen aparte (spec 042).
- La bienvenida, en su paso, y «Ofrendas y diezmos», en Anuncios, están siempre y no se quitan.
- Los demás duran lo que dura el servicio: siguen ahí al cerrar y volver a abrir la app, y se van al finalizarlo. «Recuperar el anterior» los devuelve.
- Quitar un anuncio lo borra. Si está en vivo, pregunta antes, como hoy.
- Un clic en un anuncio lo abre. Ahí se corrige con **Editar**, que tiene un solo campo de texto. Un espacio en blanco separa las líneas que se proyectan una a una, como hoy.
- Ya no hay título aparte, vigencia, archivados ni Duplicar.

## Criterios

- CA-01: no hay pestaña Anuncios, y `⌘←` y `⌘→` pasan solo por las cuatro que quedan.
- CA-02: un anuncio escrito en Mi servicio aparece en la lista, sin elegir tipo y sin proyectarse.
- CA-03: no se agregan anuncios vacíos ni repetidos.
- CA-04: la bienvenida y «Ofrendas y diezmos» siguen al finalizar el servicio, y no se pueden quitar.
- CA-05: los demás siguen al reabrir la app, se van al finalizar y vuelven al recuperar el anterior.
- CA-06: Editar cambia el texto en la lista. Lo que está en vivo no cambia hasta volver a proyectarlo.
- CA-07: los anuncios que ya están en el servicio se conservan al actualizar la app, también los de Cumpleaños y Navidad, que quedan como los demás.
- CA-08: si lo que estaba en vivo al cerrar era un anuncio, vuelve al reabrir la app.
- CA-09: la ayuda y los atajos ya no mencionan la pestaña.
- CA-10: funciona igual en la versión para High Sierra.

## Límite

Termina cuando los anuncios solo existen dentro de Mi servicio y no tienen tipos.

## Fuera de alcance

- Guardar anuncios para usarlos en otro culto.
- Agregar otros anuncios fijos o cambiar el texto de «Ofrendas y diezmos».
- Las animaciones (spec 042).

## Decisiones técnicas

- Los anuncios guardados que no están en el servicio dejan de verse. No se borran al actualizar; se van al finalizar un servicio, como hoy.
- La base de datos no cambia. Las columnas de tipo y vigencia quedan sin uso.
