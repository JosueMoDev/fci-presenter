# Interfaz

El diseño es el de la app de Flutter: zonas, tamaños, textos y comportamiento están en `docs/interfaz.md` de la raíz. Aquí va solo lo propio de High Sierra.

## Controles

- Se usan los de AppKit, para que el teclado, el foco, la edición de texto y VoiceOver funcionen como en cualquier app de Mac. Su aspecto se ajusta con `DesignSystem`.
- Un control se dibuja desde cero solo si el de AppKit no permite el diseño. Aun así hereda de `NSControl` o `NSView` y declara su nombre y su función para VoiceOver.

| Para | Se usa |
|---|---|
| Listas | `NSTableView`, que reutiliza sus filas |
| Cuadrículas de imágenes | `NSCollectionView` |
| Campos y buscadores | `NSTextField` y `NSSearchField` |
| Puntos de la predicación | `NSTextView` |
| Ventanas sobre el panel | Hojas de la ventana (`beginSheet`) |
| Elegir archivos | `NSOpenPanel` |
| Arrastrar y soltar | El de AppKit, sin librería |
| Comandos con `⌘` | El menú de la app, donde quepan. Las demás teclas, en un solo lugar |

- Colores, medidas, letra e iconos salen de `DesignSystem`. Una vista no escribe un color ni un tamaño.
- Los valores de partida son los de `app_palette.dart` y `spacing.dart`, en sus versiones clara y oscura.
- macOS 10.13 no tiene modo oscuro completo. La apariencia la dibuja la app con `Palette`. Con «la del sistema», lee si macOS usa la barra de menús oscura (`AppleInterfaceStyle`).

## Letra

- San Francisco, la del sistema: `NSFont.systemFont(ofSize:weight:)`, con los pesos `regular`, `medium`, `semibold` y `bold`. No se incluye Inter.
- Números que cambian, como el temporizador: `NSFont.monospacedDigitSystemFont(ofSize:weight:)`, para que no salten.
- El capítulo de la Biblia, y la proyección con serifa: Georgia, que viene con macOS.
- San Francisco y Inter no miden igual. Un texto que se corta se arregla con el espacio, no achicando la letra a mano.

## Iconos

SF Symbols exige macOS 11, así que no se puede usar en la iMac. En su lugar, en este orden:

1. **El icono de plantilla de AppKit**, si dice lo mismo. Toma el color del control.
2. **Uno propio en PDF vectorial**, si no hay equivalente. Se hace como plantilla, en una cuadrícula de 24 y con trazo parejo.

No se usan como están los trazos de `line_icons.dart`: algunos se ven mal. Sirven para saber qué representa cada uno. No se copian imágenes de SF Symbols sin revisar antes su licencia con el equipo.

Todos pasan por `AppIcon`, en `DesignSystem`. Una vista nunca pide una imagen por su nombre. Cada icono se revisa en la iMac a su tamaño real, en claro y en oscuro.

| Uso | Icono de AppKit (`NSImage.…TemplateName`) |
|---|---|
| Buscar | `touchBarSearch` |
| Agregar, quitar | `add`, `remove` |
| Atrás, adelante | `goLeft`, `goRight` |
| Subir, bajar | `touchBarGoUp`, `touchBarGoDown` |
| Borrar | `touchBarDelete` |
| Editar | `touchBarCompose` |
| Carpeta, mover a carpeta | `touchBarFolder`, `touchBarFolderMoveTo` |
| Importar | `touchBarDownload` |
| Abrir fuera | `touchBarOpenInBrowser` |
| Historial, recuperar | `touchBarHistory` |
| Reproducir, pausar | `touchBarPlay`, `touchBarPause` |
| Atrasar, adelantar, al inicio | `touchBarRewind`, `touchBarFastForward`, `touchBarSkipToStart` |
| Volumen, silencio | `touchBarAudioOutputVolumeHigh`, `touchBarAudioOutputMute` |
| Negrita, cursiva | `touchBarTextBold`, `touchBarTextItalic` |
| Centrado, justificado | `touchBarTextCenterAlign`, `touchBarTextJustifiedAlign` |
| Lista | `touchBarTextList` |
| Presentación de fotos | `touchBarSlideshow` |

Todos existen en AppKit desde antes de 10.13. Falta ver cómo lucen en la iMac. Música, Biblia, megáfono, pantallas, conexiones, borrador, animación, ofrendas, reloj de arena y cronómetro no tienen un equivalente claro y serán propios.

## Teclado

Las teclas son las de `docs/accesibilidad.md` de la raíz. Cambia cómo se logran:

- El foco es el de AppKit: `nextKeyView` y `acceptsFirstResponder`. El borde ámbar lo dibuja `DesignSystem`.
- Tab debe llegar a los botones aunque en macOS no esté activado «Todos los controles». Los controles base de `DesignSystem` aceptan el foco por su cuenta.
- Al escribir en un campo, las flechas y los números son del campo.
