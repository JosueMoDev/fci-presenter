# Programar para macOS 10.13

La app se compila con un SDK moderno, que ofrece funciones que High Sierra no tiene. El compilador rechaza casi todas si el mínimo es 10.13; por eso se compila siempre con `-target x86_64-apple-macosx10.13`, también para probar algo pequeño.

## No existe en 10.13

Lo marcado con ✓ se comprobó con el compilador el 2027-01-01. Lo demás sale de la documentación de Apple.

| No usar | Desde | En su lugar |
|---|---|---|
| SwiftUI, Combine | 10.15 | AppKit, y `Store` con observadores (`docs/arquitectura.md`) |
| `async`, `await`, `actor`, `Task` ✓ | 10.15 | Colas de GCD y un closure al terminar |
| Tipos `some` en lo que se devuelve ✓ | 10.15 | El tipo concreto, o `any` |
| `difference(from:)` ✓ | 10.15 | Comparar por identificador |
| `NSCollectionViewCompositionalLayout` y las fuentes `Diffable` ✓ | 10.15 | `NSCollectionViewFlowLayout` y `NSCollectionViewDataSource` |
| `NSScreen.localizedName` ✓ | 10.15 | El nombre que entrega IOKit con `IODisplayCreateInfoDictionary` |
| `NSColor(name:dynamicProvider:)` | 10.15 | `Palette`, con una versión clara y otra oscura |
| `CALayer.cornerCurve` ✓ | 10.15 | `cornerRadius` |
| `NSAppearance(named: .darkAqua)` ✓ | 10.14 | Colores de `Palette`. Para controles del sistema, `.vibrantDark` |
| `NSColor.controlAccentColor`, `separatorColor` ✓ | 10.14 | `Palette.accent` y `Palette.border` |
| SF Symbols, `NSImage(systemSymbolName:)` ✓ | 11 | Iconos de plantilla (`docs/interfaz.md`) |
| `UTType` ✓ | 11 | La extensión del archivo y `NSOpenPanel.allowedFileTypes` |
| `Logger` ✓ | 11 | `os_log` |
| `Regex`, `Duration`, `Clock` de Swift | 13 | `NSRegularExpression`, `TimeInterval` |
| `NSView.displayLink` | 14 | `CVDisplayLink` |
| Swift Testing | | XCTest |

`@MainActor` compila, pero pertenece a la concurrencia de Swift. No se usa.

## Sí existe

- `Codable`, `Result`, `Hashable`, `Identifiable` y `any`. ✓
- `NSStackView`, `NSGridView` y Auto Layout. ✓
- `CALayer.maskedCorners`, para redondear solo algunas esquinas. ✓
- `CVDisplayLink`. ✓ Está marcado como obsoleto en sistemas nuevos; en 10.13 es lo correcto.

## Reglas

- No se usa `if #available` para dar una función distinta a un sistema más nuevo. Hay un solo comportamiento, el de 10.13.
- Swift no viene en macOS 10.13. Sus bibliotecas se copian dentro de la app con `swift-stdlib-tool`.
- Que compile no prueba que funcione. Un control puede dibujarse distinto en High Sierra, y el SQLite del sistema es más viejo que el de la Mac de desarrollo.
- Una advertencia por función obsoleta se acepta solo si el reemplazo exige un sistema más nuevo.
