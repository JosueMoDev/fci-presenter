# 005 - Biblia

Estado: **terminada el 2026-12-29**. Falta Intel, en la prueba general del MVP. La spec 010 cambió varias de sus reglas; aquí ya están al día.

## Problema

La predicación cita versículos sin aviso. El operador debe llegar a cualquiera en segundos y proyectarlo, aunque no haya internet.

## Comportamiento

- La pestaña Biblia tiene el buscador y el selector de libro y capítulo.
- Las versiones son botones siempre a la vista, encima del capítulo. Un clic muestra el mismo capítulo en otra versión. El versículo en vivo cambia con ella solo si es de ese capítulo (spec 010).
- Una cita se escribe con abreviaturas y formatos comunes: `jn 3 16`, `Juan 3:16`, `1 co 13`. Enter abre el capítulo con el versículo marcado, sin proyectarlo.
- Al escribir palabras, desde tres letras, aparecen los versículos que las contienen. Primero los que tienen la frase exacta y luego el resto, en el orden de la Biblia. Ignora tildes y mayúsculas y acepta palabras incompletas.
- Los resultados ocupan el lugar del capítulo. El botón Resultados vuelve a ellos después de abrir uno.
- Un resultado abre su capítulo con el versículo marcado. Su botón lo proyecta. Enter abre el primero.
- Se muestran hasta 100 resultados, con el total encontrado.
- El capítulo se ve completo, como texto corrido, con sus títulos. Las flechas a los lados quedan siempre a la vista y pasan al anterior o al siguiente, también entre libros.
- Un clic en un versículo lo proyecta, con su cita y su versión corta. Un doble clic lo agrega al servicio (spec 010).
- Los números del teclado proyectan por número de versículo. Las flechas mueven lo que está en vivo.
- Los versículos agregados van a la sección Versículos de Mi servicio. Se guarda la referencia, no el texto.
- Cambiar de versión conserva el capítulo. La app siempre empieza en Génesis 1 de la RVR1960 (spec 010).
- Al abrir la app vuelve el versículo que estaba en vivo.
- Las versiones vienen en archivos de la app. Sus reglas están en `docs/biblia.md`.

## Criterios

- CA-01: los 66 libros se encuentran por su nombre, y las abreviaturas comunes funcionan.
- CA-02: buscar, abrir o marcar no cambia lo que está en vivo.
- CA-03: un clic proyecta un solo versículo, con cita y versión corta.
- CA-04: si la versión une varios versículos, cualquiera de sus números proyecta el grupo.
- CA-05: un versículo de Mi servicio se abre aunque no se haya entrado a la pestaña Biblia.
- CA-06: cambiar de versión conserva el capítulo.
- CA-07: si un capítulo no se puede leer, la app lo indica y lo que está en vivo no cambia.
- CA-08: cada versión presente tiene 66 libros, 1189 capítulos y ningún versículo vacío.
- CA-09: al reabrir la app vuelve el versículo que estaba en vivo.
- CA-10: `de tal manera amo` muestra Juan 3:16 entre los primeros resultados.
- CA-11: buscar no traba la interfaz ni cambia lo que está en vivo.

## Fuera de alcance

Proyectar varios versículos juntos e importar versiones desde la app.
