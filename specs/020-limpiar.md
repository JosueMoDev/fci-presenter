# 020 - Limpiar

Estado: **terminada, probada en la app real el 2026-12-30**

Reemplaza el botón **Pantalla negra** de la spec 003.

## Problema

**Pantalla negra** solo tapa lo que está en vivo: el versículo o la línea siguen elegidos detrás. No hay una forma de quitarlos y empezar de nuevo.

## Comportamiento

- El botón **Limpiar** ocupa el lugar de **Pantalla negra**. También funciona con `⌘⌫`, que se muestra en el botón.
- Quita lo que está en vivo, sin pedir confirmación. En las pantallas queda solo el fondo, y el panel dice «Nada en vivo».
- La pestaña de lo que estaba en vivo vuelve a su inicio:
  - **Biblia:** Génesis 1, desde arriba, en la versión que se esté usando. Como al abrir la app, no se proyecta y no lleva marca, para que una flecha suelta no proyecte nada.
  - **Música y Anuncios:** la lista.
  - Si se abrió desde Mi servicio, se cierra y se ve otra vez el servicio, completo.
- Si en esa pestaña ya se había abierto otra cosa para preparar lo siguiente, eso no se pierde.
- Si no hay nada en vivo, limpia lo que esté abierto en la pestaña a la vista.
- Si estaba puesto **Solo fondo**, se quita: lo próximo que se proyecte se ve.
- **Nunca borra nada guardado.** Mi servicio conserva todos sus elementos y su orden, y las canciones y los anuncios siguen en su lista. Solo se quita lo que está seleccionado en pantalla.
- No cambia de pestaña, ni el fondo, ni la versión de la Biblia.
- Un número a medio escribir se cancela.
- En un campo con texto, `⌘⌫` borra el texto, como en cualquier app de Mac. Con una ventana abierta no limpia.
- Dejar la tecla presionada limpia una sola vez.
- **Solo fondo** sigue igual: oculta el texto y permite devolverlo. Su tecla pasa a ser `⌥⌫`, que se muestra en el botón. Reemplaza a la `T`, que ya no hace nada. Cambiado el 2026-12-30, a petición del equipo. En un campo con texto, `⌥⌫` borra una palabra.
- Si la sesión guardada estaba en negro, se abre así y sale del negro al proyectar algo o al limpiar.

## Criterios

- CA-01: el botón y `⌘⌫` quitan lo que está en vivo, y en las pantallas queda solo el fondo.
- CA-02: con Jonás 4:10 en vivo, la Biblia vuelve a Génesis 1, sin marca y sin proyectar.
- CA-03: con una canción o un anuncio en vivo, su pestaña vuelve a la lista y la Biblia no cambia.
- CA-04: lo que se abrió aparte para preparar lo siguiente sigue abierto.
- CA-05: sin nada en vivo, limpia la pestaña a la vista.
- CA-06: después de limpiar, las flechas y Enter no proyectan nada, y `⌥⌫` no trae de vuelta lo anterior.
- CA-07: Mi servicio conserva los mismos elementos en el mismo orden, también si lo que estaba en vivo se abrió desde ahí. Las canciones, los anuncios, el fondo, la versión y la pestaña no cambian.
- CA-08: después de limpiar, cerrar y abrir la app no recupera lo que se quitó.
- CA-09: en un campo con texto, `⌘⌫` borra el texto y no limpia. Con una ventana abierta no hace nada.
- CA-10: ya no hay botón de pantalla negra. Solo fondo funciona como hoy.
- CA-11: `⌥⌫` oculta el texto y lo devuelve, sin quitar lo que está en vivo. Dejarla presionada lo cambia una sola vez. En un campo con texto o con una ventana abierta no cambia la proyección. La `T` no hace nada.

## Límite

Termina cuando, con un clic o con `⌘⌫`, no queda nada en vivo y la pestaña de donde salió vuelve a su inicio.

## Fuera de alcance

- Deshacer una limpieza.
- Vaciar Mi servicio. Para eso está Finalizar servicio.
- Apagar o cerrar las salidas.
