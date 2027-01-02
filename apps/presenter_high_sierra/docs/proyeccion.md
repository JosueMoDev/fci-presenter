# Proyección

El contrato es el de `docs/proyeccion.md` de la raíz: contenido abierto, un fragmento en vivo, comandos, y un motor que es una función pura `(estado, comando) → estado`. Aquí va cómo se logra con AppKit.

## Salidas

- Cada salida es una `NSWindow` sin bordes que cubre `screen.frame`, por encima del menú y del Dock. No puede ser la ventana activa: el teclado sigue en el panel.
- No se usa la pantalla completa de macOS, que cambia de espacio y tarda.
- Una pantalla se reconoce por su UUID (`CGDisplayCreateUUIDFromDisplayID`), no por su posición en la lista.
- Solo se ofrecen las externas. `CGDisplayIsBuiltin` también es verdadero en la pantalla de la iMac.
- En la pantalla del operador, la salida es una ventana pequeña que no lo tapa.
- Conectar o desconectar una pantalla avisa con `NSApplication.didChangeScreenParametersNotification`. Las demás salidas no se cierran ni se vuelven a crear.
- Abrir la ventana la muestra ya con su contenido. Nunca aparece en blanco ni con lo de otra pantalla.
- `apps/presenter/macos/Runner/OutputPlacer.swift` y `WiredDisplays.swift` ya resuelven esto en Flutter. Son la referencia, sin lo que exige un sistema más nuevo.

## Capas

De atrás hacia adelante, cada una un `CALayer`:

1. Fondo: `CAGradientLayer`, color o imagen
2. Degradado sobre la imagen
3. Animación
4. Archivo: página, foto o `AVPlayerLayer`
5. Texto y cita

- El orden exacto en cada caso es el de las specs 042, 045 y 051.
- Cambiar de fragmento toca solo la capa del texto.
- Los cambios van dentro de `CATransaction`, con las animaciones implícitas apagadas. Un fundido se pide de forma explícita.
- Cada capa usa el `contentsScale` de su pantalla.
- El texto se mide con Core Text y se busca el tamaño más grande que quepa, con los factores de `output_style.dart`.

## Animaciones

- Se describen con `CAAnimation` o `CAEmitterLayer` siempre que se pueda. Así las mueve el sistema y siguen parejas aunque el panel esté ocupado.
- Si una necesita calcular cada cuadro, usa un `CVDisplayLink` por pantalla, y solo mientras se ve. Su aviso llega en otro hilo: no toca vistas.
- Nada se dibuja con `draw(_:)` en cada cuadro.
- Las animaciones de canciones toman su posición de la hora de inicio del compás, así todas las salidas van juntas.
- Con «Reducir movimiento» activo en macOS, no se mueven.

## Video

- Un solo `AVPlayer` alimenta el panel y todas las salidas, cada uno con su `AVPlayerLayer`. Así suena una vez y no hay desfase.
- Un archivo se acepta solo si `AVAsset` dice que se puede reproducir en la iMac.

## Metas

Se miden en la iMac, con la versión final y no con la de depuración.

| Requisito | Meta |
|---|---|
| Del clic al fragmento en pantalla | Menos de 100 ms de mediana, también con una animación encendida |
| Animaciones | Parejas, a 30 cuadros por segundo o más |
| Búsqueda de canciones | Menos de 150 ms con 5 000 canciones |
| Memoria tras una hora de uso | Se estabiliza |
| Buscar, abrir un capítulo o guardar | No produce tirones en la salida |

Cuando la animación la mueve el sistema, la app no puede contar sus cuadros. Se graba la pantalla a cámara lenta con un teléfono, o se usa Instruments.
