# Church Presenter FCI - High Sierra

App nativa en Swift con AppKit para la iMac de la iglesia, que se queda en macOS 10.13.6 (High Sierra). Tiene el mismo diseño y las mismas funciones que la app de Flutter.

Este documento manda dentro de `apps/presenter_high_sierra/`. Del `AGENTS.md` de la raíz valen aquí los principios y los límites del agente. No valen su tecnología, su regla de paquetes ni sus versiones.

Si una tarea contradice este documento, el agente se detiene y pregunta.

## Dos versiones en paralelo

- Esta versión no reemplaza a la de Flutter ni a la de Electron. Las tres conviven.
- El código de Flutter y de Electron se lee y no se modifica. Es la referencia de reglas, textos y diseño.
- Las specs y los documentos de esta versión viven en esta carpeta. No se agregan a `specs/` ni a `docs/` de la raíz.
- Una función nueva de Flutter se anota en `docs/paridad.md`. Pasa a esta versión solo cuando el equipo lo decide.

## Documentos

Leer el que corresponda antes de empezar. No hace falta leerlos todos.

| Documento | Leer antes de |
|---|---|
| `docs/macos-10-13.md` | Escribir cualquier código. Dice qué no existe en High Sierra y qué se usa en su lugar |
| `docs/arquitectura.md` | Crear o mover código, casos de uso, puertos o tests |
| `docs/interfaz.md` | Crear o cambiar vistas, iconos o letra |
| `docs/proyeccion.md` | Tocar el motor, las salidas, los fondos, las animaciones o el rendimiento |
| `docs/datos.md` | Tocar la base, la búsqueda, los archivos o la copia de la biblioteca |
| `specs/001-traduccion.md` | Empezar cualquier tarea de la traducción |
| `docs/paridad.md` | Elegir qué sigue |
| `docs/adr/` | Proponer un cambio de tecnología o de arquitectura |

De la raíz, para saber qué hace la app y cómo se comporta: `docs/producto.md`, `docs/biblia.md`, `docs/accesibilidad.md` (las teclas son las mismas) y la spec de cada función.

## Lo nativo primero

Si macOS 10.13 ya trae algo que cumple la spec, se usa eso antes de escribirlo: controles, menús, diálogos de archivos, arrastrar y soltar, iconos, letra, PDF, video y base de datos. Se escribe algo propio solo si lo nativo no existe en 10.13, no permite el diseño o no alcanza las metas. El motivo se anota en `docs/paridad.md`.

## Tecnología

| Área | Se usa |
|---|---|
| Sistema | macOS 10.13 o superior, en Intel (`x86_64`) |
| Lenguaje | Swift en modo 5, con el compilador de Xcode 26.6 |
| Interfaz | AppKit, con vistas por código. Sin storyboards ni xib |
| Dibujo y animación | Core Animation, Core Graphics y Core Text |
| Letra | San Francisco, la del sistema, con sus pesos. Georgia para leer la Biblia |
| Iconos | Los de plantilla de AppKit. SF Symbols no existe en 10.13 (`docs/interfaz.md`) |
| Base de datos | El SQLite de macOS (ADR 0002) |
| PDF | PDFKit |
| Video y sonido | AVFoundation |
| Trabajo en segundo plano | Grand Central Dispatch |
| Tests | XCTest, en la Mac de desarrollo |

- Sin librerías externas. Agregar una requiere aprobación y un ADR.
- Nunca se sube el mínimo de 10.13 para que algo compile.

## Regla de dependencias

| Módulo | Puede importar | No puede importar |
|---|---|---|
| `Core` | Foundation | AppKit, SQLite, los demás módulos |
| `Infrastructure` | `Core`, SQLite, PDFKit, AVFoundation | `Display`, `Presenter` |
| `Display` | `Core`, AppKit | `Infrastructure`, `Presenter` |
| `Presenter` | `Core`, AppKit, AVFoundation | `Infrastructure`, `Display` |
| `App` | Todos | |

Cada uno se compila como módulo aparte, para que una dependencia indebida no compile. Solo `App` conecta los puertos con sus implementaciones.

## Es una traducción

La app ya está diseñada, especificada y probada en Flutter. El trabajo es pasarla a Swift con AppKit, no volver a pensarla.

- Antes de escribir un archivo se lee el de Dart que le corresponde. Se conservan reglas, textos, medidas, teclas y casos límite.
- Si la spec y el código de Dart no coinciden, vale el código, que es lo que el equipo ya probó, y se avisa.
- No se mejora, simplifica ni rediseña una función al traducirla. Si algo parece un error, se pregunta.
- Se traduce el comportamiento. La forma del código es la de Swift y AppKit: no se imitan widgets ni providers.
- Solo se aparta de Flutter lo que dice `specs/001-traduccion.md`.

## Ciclo de la traducción

Lo decidió el equipo el 2027-01-01. Reemplaza aquí al ciclo por feature de la raíz.

1. Se escribe **toda la app**, módulo por módulo, desde `Core` hacia afuera. No se hace una spec por función: las de Flutter ya existen.
2. Cada módulo se compila para 10.13 al terminarlo. Un módulo que no compila no se da por traducido.
3. Se actualiza `docs/paridad.md`.
4. **Los tests van al final:** unitarios, de integración y de estrés. Mientras tanto no se afirma que algo funciona, solo que está traducido y compila.
5. Si un test falla, se corrige la app. No se cambia el resultado esperado, que viene de Dart.
6. Con todos en verde se crea la app, y el equipo la prueba en la iMac. Que funcione en otra Mac no basta.

Terminada la traducción, una función nueva sí lleva su propia spec en `specs/`, con aprobación, tests y prueba en la iMac.

## Código

- Legible antes que corto. Nombres, archivos y tests en inglés; interfaz y documentación en español.
- Los nombres del dominio son los de Flutter: `Song`, `SongLine`, `ServicePlan`, `BibleChapter`, `Verse`, `ProjectableContent`, `Fragment`, `Output`.
- Sin comentarios. Si algo necesita explicación, se mejora el nombre o se escribe un ADR.
- `struct` y `enum` inmutables para el dominio y el estado. `final class` solo donde hace falta identidad: vistas, controladores e implementaciones de puertos.
- Sin `!`, `try!`, `as!` ni optionals implícitos. Excepción: los tests.
- `Any` solo en la frontera con una API de Apple que lo entrega, y se convierte ahí mismo a un tipo propio.
- Sin singletons propios ni estado global mutable. Las dependencias entran por `init`.
- `private` y `let` por defecto. Un tipo por archivo, funciones cortas.
- Los closures que guardan a su dueño usan `[weak self]`. Todo observador, timer, `CVDisplayLink`, reproductor o ventana se libera al cerrarse.
- La interfaz se toca solo en el hilo principal. Nada lento corre en él: ni SQL, ni archivos, ni Biblias, ni imágenes.
- Un error esperado se devuelve como `Result` con un tipo de error propio. `fatalError` y `precondition`, nunca por un dato, un archivo o una pantalla.
- Ninguna función privada de Apple.

## Trabajar dentro del sandbox del agente

- `swift build` y `swift test` fallan ahí: necesitan escrituras que el sandbox impide. `swiftc` y `xctest` sí funcionan, y por eso la compilación usa scripts (ADR 0001).
- El sandbox no deja abrir la app ni crear un `.dmg`. Esos comandos los corre el equipo.
