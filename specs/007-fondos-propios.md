# 007 - Fondos propios

Estado: **terminada, probada en la app real el 2026-12-29**

Depende de la spec 012, que administra la carpeta de imágenes.

## Problema

Solo hay cuatro fondos fijos. La iglesia necesita proyectar sobre sus propias imágenes, sin que la letra deje de leerse.

## Comportamiento

### El botón

- En **Fondo de proyección**, el color negro se reemplaza por un botón de imagen que abre un modal.
- Si el fondo en uso es una imagen, el botón muestra su miniatura y queda marcado.
- Para dejar la pantalla en negro sigue estando **Pantalla negra**. Quien tuviera guardado el fondo negro pasa al morado.

### El modal

- Muestra en miniatura las imágenes de `fci/assets`, con la que está en uso marcada.
- **Agregar imágenes** abre la ventana del sistema, donde se pueden elegir varias JPG o PNG. La app copia cada una en `fci/assets`; las originales no se tocan.
- Si la carpeta está vacía, lo dice y ofrece agregar imágenes.
- Un clic en una imagen la usa como fondo y cierra el modal. Agregar imágenes no cambia el fondo.
- Una imagen repetida no se copia otra vez. Si dos distintas se llaman igual, quedan las dos.
- Un archivo dañado no se agrega, y la app dice cuál fue.
- Cada imagen se puede borrar, con confirmación. Se borra la copia de `fci/assets`, no la original. La que está en uso no se puede borrar: primero se elige otro fondo.

### En la pantalla

- La imagen llena toda la pantalla sin deformarse. Si no tiene la misma proporción, se recortan los bordes.
- Mientras hay texto, encima de la imagen va un degradado oscuro, más fuerte detrás del texto, para que la letra se lea también sobre una imagen clara.
- Con **Solo fondo** no hay degradado. Los fondos de color nunca lo llevan.
- La imagen nueva se prepara antes de mostrarse: la pantalla nunca queda vacía entre un fondo y otro.
- Al reabrir la app vuelve la imagen elegida.
- Si la imagen ya no existe o no se puede leer, se usa el fondo morado y la app lo avisa.

## Criterios

- CA-01: el botón reemplaza al color negro y abre el modal.
- CA-02: con la carpeta vacía, el modal ofrece agregar imágenes.
- CA-03: agregar copia las imágenes en `fci/assets` y no cambia las originales ni el fondo en uso.
- CA-04: elegir una imagen la muestra en la vista previa y en las salidas, sin pasar por una pantalla vacía.
- CA-05: el texto conserva un contraste mínimo de 4,5 a 1 sobre una imagen totalmente blanca, con cada color de letra.
- CA-06: la imagen llena pantallas de distinta proporción sin deformarse.
- CA-07: cambiar de línea no vuelve a cargar la imagen.
- CA-08: la imagen elegida vuelve al reabrir la app, y también después de mover la carpeta.
- CA-09: una imagen dañada o borrada no interrumpe lo que está en vivo.
- CA-10: un archivo que no es imagen no se agrega, y se explica.
- CA-11: abrir y cerrar el modal no cambia lo que está en vivo, y sus teclas no proyectan.
- CA-12: borrar una imagen pide confirmación, y la que está en uso no se puede borrar.

## Límite

Termina cuando el operador puede agregar y borrar imágenes suyas y elegir una como fondo de toda la proyección.

## Fuera de alcance

- Videos y fondos animados.
- Fondos distintos por canción, versículo o anuncio.
- Renombrar imágenes desde la app. Se hace en el Finder.
- Elegir la intensidad del degradado.

## Decisiones técnicas

- Se guarda la imagen original y se carga en memoria con un tamaño máximo pensado para una pantalla 4K. Reemplaza la regla de `docs/proyeccion.md` que pedía guardar una copia ajustada.
- Solo quedan en memoria la imagen en uso y la siguiente.
- La sesión guarda el nombre del archivo, no su ruta. Por eso sigue funcionando al mover la carpeta.
- `file_selector`, que ya está instalado, abre la ventana para elegir imágenes.
