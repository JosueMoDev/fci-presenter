# 053 - Rediseño de Predicación

Estado: **terminada**. El equipo la dio por cerrada el 2027-01-01. Diseño aprobado por Jonás el 2027-01-01. Plan aprobado e implementado el mismo día.

## Objetivo

Preparar la predicación rápido: elegir quién predica sin escribir el trato, escribir o pegar los puntos de una vez, y variar la tarjeta entre un servicio y otro. Las siete imágenes del diseño son la referencia del aspecto; sus textos son ejemplos.

## Alcance

- Reordenar el paso Predicación.
- Selector de trato para quien predica.
- Ventana para escribir los puntos, y su proyección.
- Ventana con seis diseños de tarjeta.

Fuera de alcance: los otros pasos, el encabezado, el stepper, Atrás y Siguiente, el panel izquierdo, la búsqueda de la Biblia, y crear diseños dentro de la app.

## Comportamiento

### RF-1 Orden del paso

- Arriba a la izquierda: título, Tema y Predica. Arriba a la derecha: la tarjeta, y debajo Proyectar y Cambiar diseño.
- Abajo, dos columnas iguales: Puntos y Versículos.
- Ayuda: «El tema, quién predica, los puntos y los versículos.»
- La tarjeta cambia mientras se escribe el tema o el nombre.

### RF-2 Quién predica

- Predica es un solo campo con dos partes: el trato, con una flecha, y el nombre.
- Opciones, en orden: Hermano, Hermana, Pastor, Pastora. Al empezar, Hermano. La elegida lleva color y una marca.
- Se cierra al elegir, con un clic fuera o con Escape.
- La tarjeta muestra el trato completo y el nombre: «Hermana Yami». Nunca abreviado.
- Sin nombre, el trato no sale solo. La muestra dice «Quién predica».

### RF-3 Lista de puntos

- Sin puntos: el botón «Escribir los puntos», que abre la ventana.
- Con puntos: la lista numerada y «Editar» arriba a la derecha. Cada fila lleva número, texto y botón de proyectar. Los subpuntos no salen aquí.
- El punto en vivo lleva borde y botón verdes.
- Los puntos ya guardados se conservan.

### RF-4 Ventana de puntos

- Cada renglón es un punto, con número automático. Enter crea el siguiente.
- Negrita, cursiva y resaltado. Cada botón se enciende cuando el cursor está en un texto con ese formato.
- Subpunto con el botón o con Tab; con Mayús+Tab vuelve a ser punto. El primer renglón siempre es un punto.
- Las flechas suben o bajan el punto con sus subpuntos.
- Al pegar varios renglones, cada uno es un punto. Se quitan `1.`, `2)`, `-`, `•` y `a)`. Lo que lleva viñeta, letra o sangría debajo de un punto numerado es su subpunto. Se ignoran los renglones vacíos y el formato de origen.
- Los renglones vacíos no se guardan. Abajo a la izquierda va la cantidad de puntos, sin contar subpuntos.
- Guardar aplica; Cancelar descarta; Escape no cierra. Nada llega a la pantalla hasta Guardar.

### RF-5 Vista previa

- Muestra cómo se verá en la TV, con el fondo elegido, y cambia mientras se escribe.
- Sigue el punto donde está el cursor. También tiene flechas y «Punto 2 de 4». Con Todos juntos, las flechas no salen.

### RF-6 Cómo se proyectan

| Forma | Qué sale |
|---|---|
| Uno por uno | Solo el punto actual, con sus subpuntos |
| Se van sumando (inicial) | El actual y los anteriores, con los anteriores al 50 % |
| Todos juntos | Todos, con la misma fuerza |

- El tema va arriba a la izquierda, pequeño, en las tres. Cada punto conserva su número.
- Negrita, cursiva y resaltado también salen en la pantalla.
- La letra baja lo necesario para que todo quepa.
- Con un punto en vivo, Anterior y Siguiente pasan de uno a otro. En el primero y en el último no hacen nada.

### RF-7 Citas dentro de los puntos

- Una cita como «1 Juan 4:19» o «Hebreos 11:1-3» muestra el aviso «1 Juan 4:19 está en tus puntos», con «Agregar a versículos».
- No se ofrece si ya está en Versículos. Máximo dos avisos a la vez.
- Reconoce los libros con tildes o sin ellas, y «Salmo».
- Se agrega al guardar, con la versión de la Biblia por defecto.

### RF-8 Ventana de diseños

- «Cambiar diseño» muestra los seis con el tema, el nombre y el fondo reales. El actual va marcado. Al empezar, Clásica.
- «Usar este» lo aplica. Cancelar y Escape cierran sin cambiar nada.
- Si la tarjeta está en vivo, cambia solo al confirmar.
- El diseño se guarda con el servicio.

### RF-9 Los seis diseños

Solo el tema y el nombre sobre el fondo, con una sombra degradada y sin recuadros.

| Diseño | Lugar | Línea | Sombra desde |
|---|---|---|---|
| Clásica | Abajo, centro | Horizontal, entre tema y nombre | Abajo |
| Lateral | Abajo, izquierda | Vertical, a la izquierda, del alto del texto | Izquierda |
| Esquina | Abajo, izquierda | Horizontal, entre los dos | Abajo |
| Derecha | Abajo, derecha | Vertical, a la derecha | Derecha |
| Dos líneas | Abajo, centro | Una a cada lado del nombre | Abajo |
| Arriba | Arriba, centro | Horizontal, entre los dos | Arriba |

Un tema largo baja de renglón y de tamaño; el nombre conserva el suyo. Es una sola implementación para la TV, el panel, el paso y las ventanas.

## Estilo

- Ventana de puntos: 1120 de ancho. Ventana de diseños: 1160, en tres columnas. Esquinas de 20.
- Campo Predica: 44 de alto, con 118 para el trato.
- Resaltado y líneas `#ffb457`; nombre `#ffe2bd`; tema sobre los puntos `#ffcf96`; sombra `#08050c` al 92 %, y al 88 % en Lateral y Derecha.
- Medidas, en porcentaje del ancho de la pantalla:

| Elemento | Medida |
|---|---|
| Tema | 8 % en Clásica, 10 % en los demás; peso 700 |
| Nombre | 3,9 % en Clásica, 4 % en los demás; peso 500, y 400 en Lateral |
| Línea horizontal | 14 % de largo y 0,5 % de grueso; en Dos líneas, 10 % cada una |
| Línea vertical | 0,7 % de grueso |
| Punto | Hasta 8,6 % en Uno por uno y 6 % en las otras dos |
| Subpunto | 72 % del punto |

- El tema baja según sus letras: hasta 16, 100 %; hasta 26, 84 %; hasta 42, 68 %; hasta 64, 55 %; más, 45 %.

## Accesibilidad

- El selector de trato funciona con flechas, Enter y Escape.
- Los botones con solo un icono tienen nombre y ayuda: Negrita, Cursiva, Resaltar, Subir y Bajar.
- El foco entra en la ventana al abrirla y vuelve al botón que la abrió.

## Decisiones

1. Los nombres guardados con trato a mano («Hno.», «Hrn», «Hna.», «Hermana», «Pastor», «Pastora») pasan al selector: «Hna. Yami» queda Hermana y «Yami». Sin trato, se ven como antes y el selector dice «Trato» hasta elegir uno.
2. En el editor, Escape lleva el foco a Cancelar. Fuera del texto, Tab funciona normal.
3. Con Todos juntos en vivo, todas las filas van en verde, y Anterior y Siguiente no hacen nada.
4. Quitar, mover y corregir puntos pasan a la ventana. Se va la marca «Último proyectado».
5. La explicación de la spec 046 pasa a ser el primer subpunto.
6. Los puntos usan los tamaños y la letra de este diseño. Respetan el tamaño de texto de cada pantalla, sin pasar de lo que cabe, y ya no siguen el tipo de letra de Ajustes.
7. Cada renglón es su propio campo: no se selecciona texto de varios a la vez. No se agrega ninguna librería.

Durante la implementación:

- Si se borra el punto que está en vivo, sigue en pantalla hasta pasar a otro.
- En una pantalla más ancha que 16:9, las medidas se calculan como en una de 16:9, para que la tarjeta no suba más de la mitad.
- En el tema claro del panel, el resaltado del editor es más oscuro para poder leerse. En la pantalla siempre es `#ffb457`.
- Una cita que no existe en la Biblia no se ofrece.

## Criterios de aceptación

1. Solo cambian Predicación y lo que proyecta.
2. «Pastora» y «Ana López» dan «Pastora Ana López». El trato nunca sale solo.
3. Un servicio anterior conserva tema, nombre, puntos y versículos.
4. Una lista numerada de WhatsApp queda con un punto por renglón, sin números repetidos.
5. Mover un punto lleva sus subpuntos.
6. Quitar el resaltado devuelve el color normal.
7. Cancelar deja los puntos como estaban. Escribir no cambia lo que está en vivo hasta Guardar.
8. Las tres formas coinciden con la imagen, y Siguiente proyecta el que sigue.
9. Una cita se puede agregar, y no se ofrece si ya está.
10. Los seis diseños coinciden con la imagen. Un tema largo no se corta ni se encima.
11. Cambiar el diseño en vivo se ve solo al confirmar, y se conserva al volver a abrir.
12. Todo se puede hacer con el teclado.

## Cómo se comprueba

- Tests con el id de cada requisito en el nombre: `053 RF-4 …`.
- `tool/check_app.sh` abre la app y la recorre sola en ciclos, con datos en memoria. En la app instalada y en la iMac se revisa a mano.

## Tests aprobados que cambiaron

El diseño nuevo contradice estos tests de la spec 046 y de la tarjeta:

- Se reemplazaron los que usaban el campo Agregar, la edición en la fila, arrastrar, «Último proyectado» y la explicación.
- Un punto en vivo cambia al guardar; antes esperaba a proyectarse otra vez.
- «Punto 1» encima del texto ahora es el número al lado.
- La muestra de la tarjeta dice «Hermano Ana Ruiz», con el trato inicial.
- Dos tests de la base esperan la versión 11 en lugar de la 10.
