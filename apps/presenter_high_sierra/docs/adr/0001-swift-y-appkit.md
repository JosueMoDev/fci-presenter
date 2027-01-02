# ADR 0001 - Swift con AppKit para High Sierra

Estado: **aprobado por el equipo el 2027-01-01**.

## Contexto

La iMac de la iglesia se queda en macOS 10.13.6. El motor de Flutter exige macOS 12. La versión con Electron abre, pero el equipo informa que va lenta y que algunas cosas no funcionan como se espera.

El 2027-01-01 se comprobó, en la Mac de desarrollo, que Xcode 26.6 compila AppKit y SQLite para `x86_64` con macOS 10.13 como mínimo. No se ha ejecutado en la iMac: el equipo decidió traducir la app completa y probarla ahí al final.

## Decisión

- Una app aparte, nativa, en `apps/presenter_high_sierra/`. Convive con Flutter y con Electron.
- Swift en modo 5 y AppKit, sin librerías externas.
- Las mismas capas y los mismos nombres del dominio que en Dart.
- Un solo proceso para el panel y las salidas.
- Se compila con scripts que llaman a `swiftc`, un módulo a la vez. Se descartó SwiftPM porque no funciona dentro del sandbox del agente, y tener dos formas de compilar las haría distintas con el tiempo. Se comprobó que así también corre XCTest.

## Alternativas

- **Mejorar la versión de Electron:** menos trabajo, pero cada cuadro redibuja la ventana entera y Chromium 116 ya no recibe parches.
- **SwiftUI:** exige macOS 10.15.
- **Objective-C:** funciona en 10.13 sin copiar bibliotecas, pero es más propenso a errores y queda lejos del código de Dart.
- **Volver a una versión vieja de Flutter:** se descartó en el ADR 0002 de la raíz.

## Consecuencias

- Un problema propio de la iMac, como la fluidez, se descubre al final, con la app ya escrita.
- Las reglas de negocio existen dos veces, en Dart y en Swift. Los tests traducidos de Dart detectan las diferencias.
- Una función nueva se construye dos veces si se quiere en las dos versiones.
- No hay proyecto de Xcode. Se puede editar en cualquier editor, pero Xcode no completa el código entre módulos.
- Apple puede dejar de admitir 10.13 en un Xcode futuro. Hay que conservar el 26.6.
- El panel y las salidas comparten proceso: si la app se cierra por un error, se cierran también las salidas. Por eso las reglas contra `!` y `fatalError` no admiten excepciones fuera de los tests.
