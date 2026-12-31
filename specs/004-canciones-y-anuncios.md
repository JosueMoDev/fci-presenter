# 004 - Canciones, anuncios y servicio

Estado: **terminada el 2026-12-29**. Falta Intel, en la prueba general del MVP.

La spec 041 quita la pestaña Anuncios, la vigencia, los archivados y Duplicar.

## Problema

La iglesia necesita su propio cancionero y sus anuncios, guardados en la computadora y fáciles de encontrar durante el culto.

## Comportamiento

- **Nueva canción** y **Nuevo anuncio** abren un formulario. La letra se pega en un solo campo y al lado se ve cómo queda dividida en líneas.
- Canción: título y letra obligatorios; artistas, géneros y temas opcionales, separados por comas.
- Anuncio: título y texto obligatorios; último día de vigencia opcional. Desde el día siguiente aparece en Archivados.
- Un anuncio se puede duplicar. La copia se revisa antes de guardarla.
- Cancelar con cambios sin guardar pide confirmación. Si falla el guardado, lo escrito se conserva.
- Guardar abre el contenido en el panel. Editar actualiza el panel y Mi servicio, pero nunca lo que está en vivo.
- Mientras el formulario está abierto, el teclado solo escribe en él.
- Si la búsqueda coincide con la letra, el resultado muestra esa línea y un botón para proyectarla.
- Se quitan los contenidos de ejemplo.
- El ícono de borrar, en la lista de la Biblioteca, elimina la canción o el anuncio de la biblioteca y de Mi servicio. Siempre pide confirmación.
- Quitar una canción de Mi servicio no la borra de la biblioteca.
- Mi servicio siempre muestra cuatro secciones, en este orden: Bienvenida, Música, Versículos y Anuncios. Cada elemento entra solo en la suya.
- Dentro de una sección, el orden se cambia arrastrando la fila. Una fila no sale de su sección.
- Bienvenida lleva un solo anuncio, que se elige entre los del servicio. Al elegir otro, el anterior vuelve a Anuncios.
- **Finalizar servicio**, con confirmación, vacía Mi servicio y quita todos los anuncios. Las canciones se conservan.
- El último servicio finalizado se puede recuperar hasta que se finalice otro.
- Al abrir la app vuelven Mi servicio, los anuncios, el fondo y lo que estaba en vivo. Las salidas se abren a mano.

## Criterios

- CA-01: una canción guardada sigue ahí, con todos sus datos, al cerrar y abrir la app.
- CA-02: `corazon` encuentra `corazón`, y se aceptan palabras incompletas.
- CA-03: una frase se encuentra aunque abarque dos líneas.
- CA-04: los resultados salen por título, artista y letra, en ese orden.
- CA-05: no se guarda nada sin título ni texto, y el formulario dice qué falta.
- CA-06: editar o guardar no cambia lo que está en vivo.
- CA-07: un anuncio vencido se archiva; no se borra.
- CA-08: borrar o finalizar no cambia lo que está en vivo.
- CA-09: tras un cierre imprevisto se recupera el servicio, los anuncios, el fondo y lo que estaba en vivo.
- CA-10: un servicio finalizado se recupera completo, con sus anuncios.
- CA-12: arrastrar cambia el orden solo dentro de la sección, y el orden se conserva al reabrir.
- CA-11: actualizar la app conserva las canciones y los anuncios guardados.

## Fuera de alcance

Canciones relacionadas, importar desde archivos y servicios por fecha.
