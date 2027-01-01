# 027 - Pantallas en el panel

Estado: **terminada, probada en la app real el 2026-12-30**. Falta Intel, en la prueba general del MVP.

El diseño y los requisitos son de Jonás. Reemplaza la pestaña Pantallas de las specs 003 y 022. Abrir, cerrar y ajustar cada salida funciona igual.

## Problema

- Las pantallas conectadas aparecen dos veces: en el panel en vivo y en la pestaña Pantallas.
- Para empezar a proyectar hay que salir de lo que se está haciendo e ir a otra pestaña.

Todo lo de las pantallas queda en un solo lugar, siempre a la vista, y encender o apagar una toma un clic. La prioridad es que sea fácil de usar.

## Diseño

Cinco imágenes de Jonás: dos pantallas con una apagada, las dos encendidas, una sola, ninguna, y tres en una ventana grande. Son la referencia de aspecto; sus datos son ejemplos. Donde no coinciden con los requisitos, valen los requisitos: encima de las tarjetas no va «Proyectando en 1 de 2» ni «Proyectar en todas».

## Comportamiento

### RF-1. Una sola ubicación

- La pestaña Pantallas desaparece. Todo lo que se hacía ahí se hace en el panel izquierdo, que se ve en todas las pestañas.
- El panel tiene, de arriba abajo: las tarjetas, qué está en vivo, los controles y el fondo de proyección. Encima de las tarjetas no va ningún texto ni botón.

### RF-2. Tarjetas

- Conservan sus datos y acciones: nombre, estado, resolución, conexión, Proyectar o Dejar de proyectar, «Aa» y, si el fondo es una imagen, el degradado.
- La vista previa va de borde a borde y muestra lo que tiene esa pantalla. Su espacio es 16:9 en todas. Una pantalla con otra proporción se ve completa y centrada, con franjas negras.
- La vista previa se achica cuando falta alto, para que la tarjeta quepa entera con sus botones. Una tarjeta de 480 de ancho o más la lleva a la izquierda, con los datos y los botones a la derecha.
- No hay dibujo del dispositivo. Un ícono junto al nombre indica si es TV, monitor o tableta: TV si la conexión es AirPlay, tableta si es Sidecar y monitor en lo demás. No se adivina por la marca.
- El nombre se lee completo, con el estado debajo. La marca, si se conoce, sale al pasar el ratón por el nombre.
- La conexión lleva ícono y texto: «Cable», «AirPlay» o «Sidecar». macOS no informa si el cable es HDMI. Sin dato, no aparece.
- Encendida: borde morado, punto verde y «Proyectando». Apagada: punto gris, «Sin proyectar» y la vista previa oscurecida, para ver qué saldrá al encenderla.
- Si los tres botones no caben en una fila, pasan a otra. Nada se corta.
- En la pantalla donde está el panel del operador, el botón dice «Ventana pequeña». Al pasar el ratón explica «Proyectar en ventana pequeña».

### RF-3. Lista adaptable

- Caben tantas tarjetas por fila como permita un ancho mínimo de 260 con 12 de separación, nunca menos de 2 ni más de 4. Deben salir 2 en ventanas de 1280 y 1440, 3 en 1920 y 4 en 2560.
- Si hay menos pantallas que columnas, se reparten todo el ancho. Una sola lo ocupa completo.
- Si varias filas no caben, se desplazan solo las tarjetas, con la barra de desplazamiento siempre a la vista y sin tapar los botones. Los controles quedan siempre visibles.
- No hay un límite de pantallas.

### RF-4. Ancho del panel

- Lado a lado, la base es 560 para el panel y 620 para el contenido. Lo que sobra se reparte en partes iguales.
- Si la base no cabe, en ventanas de menos de unos 1230, el panel va arriba y el contenido abajo. Desde 1000, el fondo y el reloj van al lado de las tarjetas para dejarles más alto.

### RF-5. Proyectar

- Todas las pantallas encendidas muestran lo mismo. Cada una se enciende y se apaga solo desde su tarjeta, sin afectar a las demás.
- Encender una muestra lo que está en vivo en ese momento.
- Los botones Proyectar de Mi servicio siguen igual: cambian lo que está en vivo y no encienden pantallas.

### RF-6. Conectar y desconectar

- Las tarjetas aparecen y desaparecen solas. Una recién conectada dice «Sin proyectar» y espera al operador, también a mitad del culto.
- Desconectar una no interrumpe a las demás.

### RF-7. Qué está en vivo

- Si alguna pantalla proyecta, «En vivo: » y el nombre del contenido. Si ninguna, «Preparado: » y el nombre. Sin contenido, «Nada en vivo», como hoy.
- El aviso «No se pudo cambiar la salida. Intenta de nuevo.» sale ahí mismo.

### RF-8. Sin pantallas conectadas

- En lugar de las tarjetas, un recuadro con un ícono de monitor, «No hay pantallas conectadas» y «Conecta la TV por cable o por AirPlay y aparecerá aquí sola.»
- Lo demás se puede usar igual.

### RF-9. Rendimiento

- Las vistas previas se dibujan en tamaño reducido y no hacen más lenta la proyección.

## Accesibilidad

- El estado siempre se lee en palabras, no solo por color.
- El lector de pantalla anuncia cuando una pantalla se enciende, se apaga, se conecta o se desconecta.
- Todo se puede usar con Tab, con foco visible y en el orden de las tarjetas, fila por fila.
- «Aa» se anuncia como «Tamaño del texto en» y el nombre de la pantalla, con su porcentaje.
- Los botones de las tarjetas miden 44 de alto.

## Medidas

| Elemento | Medida |
|---|---|
| Esquinas de la tarjeta | 16 |
| Separación entre tarjetas | 12 |
| Ícono del dispositivo | 22, en un cuadro de 40 con esquinas de 10 |
| Botones | 44 de alto |

Los colores son los del tema de la app, en claro y en oscuro.

## Criterios

- CA-01: no existe la pestaña Pantallas, y `⌘←` y `⌘→` recorren las otras cinco.
- CA-02: las tarjetas se ven en todas las pestañas, sin ningún texto ni botón encima.
- CA-03: con alto suficiente, la vista previa llena el ancho de la tarjeta en 16:9. No hay dibujo del dispositivo.
- CA-04: una pantalla que no es 16:9 se ve completa y centrada, con franjas negras.
- CA-05: encendida y apagada se distinguen por el borde, el estado y la vista previa oscurecida.
- CA-06: «Samsung 6 Series (55)» se lee sin cortes, con el estado debajo.
- CA-07: se ven la resolución y la conexión con su nombre. Un dato desconocido no aparece, y la marca sale en el nombre.
- CA-08: cada tipo de dispositivo tiene su ícono; sin datos, el de monitor.
- CA-09: con cinco pantallas salen 2 por fila en 1280 y 1440, 3 en 1920 y 4 en 2560, sin cortes.
- CA-10: con menos pantallas que columnas se reparten el ancho, y una sola lo ocupa completo.
- CA-11: con más tarjetas de las que caben, los controles siguen visibles y se llega a la última tarjeta.
- CA-12: con dos encendidas, un clic cambia ambas. Con una apagada, solo proyecta la otra.
- CA-13: encender y apagar una pantalla no cambia lo que está en vivo ni las demás.
- CA-14: una pantalla recién conectada no proyecta sola, y desconectar una no interrumpe a la otra.
- CA-15: el resumen dice «En vivo:», «Preparado:» o «Nada en vivo», según el caso.
- CA-16: sin pantallas se ve el recuadro y se puede preparar el servicio.
- CA-17: el tamaño del texto y el degradado se ajustan por pantalla desde su tarjeta, como en las specs 023 y 024.
- CA-18: un fallo al encender se avisa en el panel y se puede reintentar.
- CA-19: se anuncia al lector cuando una pantalla se enciende, se apaga, se conecta o se desconecta.
- CA-20: Tab recorre los botones de las tarjetas en orden, sin mezclarse con el contenido, y miden 44 de alto.
- CA-21: el botón de la pantalla del operador avisa que será una ventana pequeña.
- CA-22: el panel y el contenido se reparten el ancho según RF-4, y en 800 × 700 nada se sale de su lugar.
- CA-23: en claro y en oscuro, el estado tiene un contraste mínimo de 4,5 a 1.
- CA-24: en la app real, con dos pantallas a la vez, la proyección es tan fluida como antes, en Apple Silicon y en la iMac Intel.
- CA-25: con una o dos pantallas, en ventanas de 1000 × 700 en adelante, la tarjeta y el botón Proyectar se ven enteros sin desplazar.
- CA-26: si hay más tarjetas de las que caben, la barra de desplazamiento se ve siempre y no tapa los botones.
- CA-27: la salida cubre toda la pantalla, también las cuatro esquinas.

## Límite

Termina cuando todo lo que se hacía en la pestaña Pantallas se hace desde el panel, en cualquier tamaño de ventana.

## Fuera de alcance

- Que Proyectar en Mi servicio encienda las pantallas: va en una spec siguiente, con otra función que pedirá Jonás.
- Enviar un contenido distinto a cada pantalla.
- Los atajos de Mi servicio y de las listas: spec 028.
- Cambios en las ventanas de tamaño y degradado, o en las demás pestañas.

## Decisiones técnicas

- Solo cambia `presenter`. `OutputsNotifier`, `core`, la parte nativa, la base de datos y las dependencias siguen igual.
- `LibrarySection` pierde `outputs`. Se quitan `OutputsPanel`, `OutputPreviews` y `DeviceDrawing`.

## Tests que cambian

Aprobados antes, chocan con lo decidido aquí:

| Test | Cambio |
|---|---|
| `outputs_panel_test.dart`, `output_cards_test.dart` y `output_device_test.dart` | Se reescriben para las tarjetas del panel. Se quitan el dibujo, el estado apagado sin vista previa y las medidas de la spec 022 |
| `output_previews_test.dart` | Prueba las vistas previas de las tarjetas. Sin pantallas ya no hay vista previa |
| `stuck_outputs_test.dart` y `output_text_size_test.dart` | Ya no abren la pestaña. El botón de la pantalla del operador dice «Ventana pequeña» |
| `output_image_shade_test.dart` | Ya no abre la pestaña. Los tres botones pueden ocupar dos filas |
| `service_welcome_test.dart` y `service_sermon_test.dart` | Sin pantallas encendidas el resumen dice «Preparado:» |
| `service_announcements_test.dart` | Conecta una pantalla, porque sin ella no hay vista previa |
| `library_panel_test.dart` | Simula una pantalla conectada y sin proyectar, porque sin ella no hay vista previa |
| `projection_screen_test.dart` | Sin pantallas encendidas el resumen dice «Preparado:» |
| `appearance_test.dart` | Se quita Pantallas de las pestañas que recorre |
| Ayudas de `support/` | Los paneles de prueba empiezan con una pantalla conectada, y las tarjetas se buscan sin abrir la pestaña |
