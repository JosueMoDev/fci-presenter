# ADR 0003 - Leer PDF y recibir archivos arrastrados

Estado: **aprobado el 2026-12-31**. El arrastre funciona en Electron 26; en Mac, falta confirmarlo con `OperatorRegistrar`.

## Contexto

La spec 033 necesita dibujar páginas de PDF y recibir archivos desde Finder. Flutter no hace ninguna de las dos. Lo que se elija debe funcionar en Mac, Windows y Linux, con `multiview_desktop`, y en la versión web dentro de Electron 26, sin internet.

El prototipo `spikes/archivos` midió, con un PDF de 200 páginas simples a 1920 de ancho, en una Mac con Apple Silicon:

| Versión | Abrir | Página, mediana | Página, peor |
|---|---|---|---|
| Mac | 11 ms | 3 ms | 118 ms |
| Electron 26 | 345 ms | 16 ms | 752 ms |

En las dos se distingue un PDF con contraseña de uno dañado. Falta medir en la iMac y con PDF más pesados.

## Propuesta

| Librería | Versión | Para qué | Licencia |
|---|---|---|---|
| pdfrx | 3.9.2 | Dibujar cada página como imagen, con PDFium | MIT |
| desktop_drop | 0.8.4 | Recibir los archivos que se sueltan en la ventana | Apache 2.0 |

- Solo se usa de `pdfrx` el dibujo de páginas. Su visor no se usa.
- `core` define el puerto para leer un PDF y no conoce la librería.
- La página siguiente y la anterior se dibujan antes de pedirlas. Una página lenta nunca deja vacía la pantalla.

## Alternativas

- **desktop_drop 0.9.2:** exige `cross_file` 0.4, y `file_selector` 1.1.0 usa la 0.3. No se pueden instalar juntas.
- **Código propio para cada sistema:** evita las librerías, pero obliga a escribir y mantener la lectura de PDF y el arrastre en Mac, Windows, Linux y Electron.
- **Convertir el PDF en imágenes antes de traerlo:** no requiere código, pero deja ese trabajo al operador.

## Consecuencias

- En Mac, `desktop_drop` busca la ventana número 0 y con `multiview_desktop` la principal es la 1, así que no se instala ni avisa. `OperatorRegistrar`, en `macos/Runner`, le entrega la ventana principal.
- La versión para High Sierra crece unos 6 MB.
- La primera compilación en Mac descarga PDFium desde GitHub, con su suma verificada por la librería. La app ya instalada no descarga nada.
- `desktop_drop` se queda en 0.8.4 hasta que `file_selector` admita `cross_file` 0.4.
