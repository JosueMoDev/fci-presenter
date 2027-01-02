# Paridad con Flutter

Qué specs de la raíz ya están en esta versión. Estados: **falta**, **traducida** (escrita y compila), **con tests** (sus tests pasan), **lista** (probada en la iMac) y **no aplica**.

Punto de partida: las specs 001 a 053, como estaban el 2027-01-01. Las etapas dan el orden; no hay que detenerse entre una y otra.

## Etapa 1. Base

| Specs de Flutter | Qué se lleva | Estado |
|---|---|---|
| 003 | Motor de proyección | Traducida |
| 004, 052 | Canciones y su búsqueda | Traducida |
| 005, 016 | Biblia, citas y nombres de libros | Traducida |
| | Base de datos y copia de la biblioteca | Traducida |

## Etapa 2. Proyectar

| Specs de Flutter | Qué se lleva | Estado |
|---|---|---|
| 001, 022, 025, 027 | Pantallas, tarjetas y salidas | Traducida |
| 006, 013, 014 | Carga, icono y cierre de la ventana | Traducida |
| 003, 015, 020 | Panel, apariencia y Limpiar | Traducida |
| 023, 024 | Tamaño del texto y degradado por pantalla | Traducida |
| 004, 035, 044, 052 | Música: lista, editor, relacionadas e importar | Traducida |
| 005, 010, 016, 018, 019 | Biblia | Traducida |
| 017, 028 | Teclado de pestañas y listas | Traducida |

## Etapa 3. Mi servicio

| Specs de Flutter | Qué se lleva | Estado |
|---|---|---|
| 026, 028, 040 | Los pasos, el orden y su buscador | Traducida |
| 029, 037 | Proyectar en una pantalla y Detener | Traducida |
| 041 | Anuncios | Traducida |
| 046, 053 | Predicación | Traducida |
| 047 | Bienvenidas y listas | Traducida |

## Etapa 4. Medios

| Specs de Flutter | Qué se lleva | Estado |
|---|---|---|
| 007, 012, 043 | Fondos, carpeta y fondos que cambian | Traducida |
| 042 | Las once animaciones | Traducida |
| 045, 049, 050, 051 | Fondo de cada canción | Traducida |
| 033, 036 | PDF y fotos | Traducida |
| 034 | Video | Traducida |
| 038, 039 | Temporizador, cronómetro y chicharra | Traducida |

## Etapa 5. Cierre

| Specs de Flutter | Qué se lleva | Estado |
|---|---|---|
| 011, 021 | Ajustes | Traducida |
| 031, 032 | Foco, Tab y flechas | Traducida |
| 048 | Metas de rendimiento | Traducida; se miden en la iMac |
| 030 | Instalador y ensayo de una hora | `tool/app.sh` crea la app; falta el ensayo |

## Avance por módulo

| Módulo | Estado |
|---|---|
| Core | Con tests: los 187 de Dart pasan |
| Infrastructure | Con tests: pasan los de Dart que no son de Electron. Traducido: SQLite, repositorios, copia de la biblioteca, Biblias, carpeta de imágenes y PDF |
| Display | Con tests: los que aplican a AppKit. Traducido: pantallas, ventanas de salida y elegir carpeta |
| Presenter, sistema de diseño | Traducido: paleta, letra, iconos, foco, botones, campos, hojas, selector de pasos y rueda de números |
| Presenter, salida | Traducido: texto, cita, reloj, tarjeta, puntos, visitantes, fondos, degradado, imágenes, PDF, fondos en movimiento y animaciones |
| Presenter, funciones del panel | Traducido: todas las secciones, Mi servicio, editores, diálogos, Ajustes, teclas y la ventana del operador |
| App | Traducido: arranque, menú, conexión de puertos, copia de la biblioteca y `tool/app.sh`, que incluye el runtime de Swift 5 |

## No aplica

| Spec | Por qué |
|---|---|
| 008 | Aplazada también en Flutter |
| 044, etapa 2 | Sin aprobar en Flutter |

## Diferencias acordadas

| Qué | Por qué |
|---|---|
| Iconos de AppKit, o propios nuevos | Los de Flutter se ven mal en algunos casos, y SF Symbols exige macOS 11 |
| Letra San Francisco en el panel | Es la del sistema |
| Biblioteca y carpeta propias | No afectar a la versión de Electron |
| Sin convertidor de video | Existe por Electron |
| Sin `VideoFollower` ni `VideoBeat` | Un solo `AVPlayer` alimenta todas las salidas; no hay reproductores que sincronizar |
| Otro generador de números al azar | El de Dart no existe en Swift. Las animaciones se ven igual de variadas, pero las piezas no caen en el mismo lugar |
| Iconos sin equivalente en AppKit | Por ahora se dibujan con los trazos de Flutter, más gruesos. Se rediseñan al revisarlos en la iMac |
| Biblia, resultados: las versiones y el conteo quedan fijos arriba de la lista | En Flutter se desplazan con ella. `NSTableView` no mezcla filas de otro tipo sin complicar las marcas |
| Barra de carga propia, de 2 pt | `NSProgressIndicator` no baja a 2 pt |
| Cuadrículas de imágenes con `NSCollectionView` | Lo nativo |
| El capítulo de la Biblia es un solo `NSTextView` | Título, bloques y derechos en un mismo texto, como lo lee VoiceOver |
| Trato del predicador con `NSMenu` | El menú nativo, en lugar de `MenuAnchor` |
| Elegir y arrastrar archivos con `NSOpenPanel` y el arrastre de AppKit | Lo nativo |
| «Convirtiendo» con `NSProgressIndicator` girando | Lo nativo |
| Mi servicio guarda la posición de cada paso en memoria | Equivale a `PageStorageKey` |
| Etiquetas del editor encima de cada campo | `NSTextField` no tiene la etiqueta flotante de Material |
| Foco con Mayúsculas y flechas: se elige el control más cercano en esa dirección | AppKit no tiene foco por dirección. Se imita la regla de Flutter: primero los que están en la misma franja |
| Todas las teclas del panel pasan por `OperatorKeys`, antes que el control con foco | Es el orden de Flutter, donde los atajos del panel van antes que los del texto y los botones. Los controles deslizantes, la regla del reloj y la rueda de números se quedan sus flechas, como en Flutter |
| `⌘K`, `⌘L`, `⌘N`, `⌘P` y F1 no están en el menú | Un atajo del menú se activaría también con una hoja abierta. El menú tiene Edición, para copiar y pegar en los campos, y Ayuda › Teclas |
| La tarjeta de Mi servicio se ajusta a su contenido con una restricción de baja prioridad | Equivale a `Flexible` con `mainAxisSize.min` |
| El ícono del `.app` se arma con `tool/icns.py` | `iconutil` no funciona dentro del sandbox del agente |
| Sin los tests de `ElectronLibrary`, `ElectronAssetStore` ni `ElectronVideoConverter` | Esta versión no tiene esas piezas |
| Un video se copia de un archivo a otro (`saveFile`), no por partes | `FileManager` copia el archivo entero sin cargarlo en memoria. Sus tests son los de Dart para guardar por partes |
| Sin los tests de los canales de Flutter, los permisos de carpeta ni los plazos de 5 s de las ventanas | Aquí las pantallas se leen de `NSScreen`, la carpeta es una ruta y `NSWindow` abre y cierra en el acto, sin esperar a un plugin |
| La lectura de cada pantalla es una función pura (`ScreenDetails`) | Para probar marcas, conexión y tableta sin pantallas reales, como en `externalOutputsFromJson` |
| Los tests de Display y Presenter compilan en debug | Usan `@testable import` |
| Los tamaños repartidos se comparan con 1 pt de tolerancia | AppKit redondea los marcos a píxeles enteros. Dos tarjetas de 262,5 pt quedan en 262 y 263 |
| Sin pantallas, los tests muestran las hojas como ventanas sueltas | En el sandbox del agente xctest corre sin pantallas, y ahí `beginSheet` no adjunta nada. `Tests/PresenterTests/Support/SheetStand.swift` cambia, solo en los tests y solo sin pantalla, `beginSheet`, `endSheet`, `attachedSheet`, `sheetParent`, `sheets` y `constrainFrameRect`. La app no cambia |
| Los tests de búsqueda de canciones miden sobre el código optimizado | `tool/test.sh` compila en release por defecto, como se entrega la app. En debug, dos búsquedas pasan de 50 ms |

## Cambios de Flutter después del punto de partida

Ninguno todavía. Cada uno se anota con su fecha, su spec y si pasa a esta versión.
