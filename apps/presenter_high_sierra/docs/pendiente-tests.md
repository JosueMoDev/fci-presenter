# Tests pendientes de la traducción

Nota de avance. Se borra cuando todos los tests estén traducidos y en verde.

## Dónde quedó (2027-01-02, 09:30)

En verde:

| Módulo | Tests |
|---|---|
| CoreTests | 187 |
| InfrastructureTests | 82 |
| DisplayTests | 12 |
| PresenterTests | 99 |

PresenterTests tiene 13 archivos traducidos, en `Tests/PresenterTests/Projection/` y `Startup/`.

Sigue: `output_image_shade_test.dart`.

## Errores de la app corregidos con estos tests

- **La ventana se achicaba sola** al abrir Anuncios y en ventanas angostas. `gap()` fijaba ancho y alto obligatorios. Dentro de una columna estirada chocaba con el ancho de la columna, y AppKit angostaba la ventana. Ahora `GapView` fija solo el eje de la pila que lo contiene.
- **Los iconos del sistema se veían deformados.** No son cuadrados y se dibujaban estirados en un cuadrado. Ahora `AppIcon.image` los centra en un lienzo cuadrado.

- **Ajustes se caía al abrirlo en una ventana ancha.** Se activaba una restricción entre vistas sin padre común (`SettingsPieces.swift`).
- **Tarjetas de salida:**
  - Una tarjeta podía quedar de 32 px de ancho. Ahora cada fila fuerza anchos iguales.
  - Los nombres largos se cortaban. Ahora parten en varias líneas.
  - No cabían en ventanas chicas. Se tradujeron `FittedHeight` y `ShrinkableHeight` de Dart: la vista previa se achica hasta 72 px.
- **Tab no llegaba a los botones** que aparecen después de abrir la app. `PaletteWindow` activa `autorecalculatesKeyViewLoop`.
- **El panel de proyección no cambiaba de ancho** al cambiar el tamaño de la ventana. `ProjectionScreen` ahora calcula desde su propio marco.

## Cambios del arnés (`Tests/PresenterTests/Support/`)

- `settle()` espera hasta que el estado de la app deja de cambiar, como `pumpAndSettle`. Para los tiempos exactos está `pause(until:)`.
- `tap` pulsa directo los botones.
- Las teclas pasan por `performKeyEquivalent` y llegan a la hoja abierta, si hay una.
- `SheetStand.swift`, el doble del servidor de ventanas para cuando no hay pantalla, ahora también hace:
  - que Esc llame a `cancelOperation`;
  - que Tab y ⇧Tab muevan el foco;
  - que los marcos no se recorten.

## Lo que falta

En `apps/presenter/test/features/projection`:

- Traducir `output_image_shade_test.dart` y `output_text_size_test.dart`.

Los 17 archivos de `apps/presenter/test/features/service_plan`, todos por traducir. Ya está `ServiceApp`.

Después, el resto de `apps/presenter/test`, el recorrido de integración y los tests de estrés.

Al final, con todo en verde:

1. Correr la suite completa.
2. Actualizar `docs/paridad.md`.
3. Crear la app y probarla en la iMac.

## Preguntas abiertas para el equipo

1. ¿Se queda este mensaje, que inventé yo: «No se pudo copiar la biblioteca de la otra versión. La app empieza vacía.»?
2. ¿Qué texto se muestra si la biblioteca de Electron tiene un esquema anterior al 11?
3. La carpeta de recursos: ¿se queda en `~/dev` como en Flutter, o es una carpeta propia copiada de la de Electron, como dice `docs/datos.md`?
