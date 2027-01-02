# Tests pendientes de la traducción

Nota de avance. Se borra cuando todos los tests estén traducidos y en verde.

## Dónde quedó (2027-01-01)

En verde:

| Módulo | Tests |
|---|---|
| CoreTests | 187 |
| InfrastructureTests | 82 |
| DisplayTests | 12 |
| PresenterTests | 58 |

Detalle de PresenterTests:

- `Startup/HarnessTests`: 1
- `Projection/ProjectionKeyboardTests`: 14
- `Projection/ClearScreenTests`: 15
- `Projection/CloseGuardTests`: 4
- `Projection/SessionKeeperTests`: 4
- `Projection/StuckOutputsTests`: 5
- `Projection/ProjectToTests`: 22 tests, con 25 fallos

### Se quedó en `Projection/ProjectToTests.swift`

El archivo está traducido completo de `project_to_test.dart`, pero todavía no pasa.

Casi todos los fallos son del mismo tipo: después de `send(app, 0, "band")`, la salida «band» sigue mostrando la bienvenida, y en su tarjeta no aparecen «Siguiente en Músicos» ni «Volver a lo general». Es decir, confirmar en la hoja «Proyectar en…» no está mandando el contenido a una sola pantalla.

Lo primero que hay que revisar mañana:

1. `tapInSheet(inSheet("Proyectar"))`, en `Support/HarnessActions.swift`. Puede estar pulsando otro botón con el mismo texto, o la hoja puede cerrarse antes de que `finish` entregue el destino. En `askWhereToProject` (`Sources/Presenter/Screens/Projection/ProjectToSheet.swift`) la respuesta sale en el cierre de `sheet.close`.
2. `shown(id)` lee `LiveOutputView.canvas.scene`. Hay que confirmar que la tarjeta vuelve a dibujar cuando cambia `context.apart`.
3. Si el arnés está bien y aun así falla, es un error de la app. En ese caso se corrige la app, nunca lo esperado de Dart.

## Cambios de esta sesión

En la app:

- `OutputCardView` tiene los identificadores `output-card-<id>` y `output-toggle`.
- `TargetOption` tiene `target-<id|all>`, y la hoja «Proyectar en…» tiene `project-to`. Son las mismas claves que en Dart.
- `OutputCanvas.scene` pasó a `private(set)`, para que los tests lo puedan leer.

En los tests (`Tests/PresenterTests/Support/`):

- `HarnessActions.swift`: teclas, clics, `openLibrary`, `openPanel` y helpers de tarjetas y hojas.
- `HarnessBible.swift`: Biblia, `command`, `clear` y pasos del servicio.
- `ServiceApp.swift`: traducción de `service_app.dart`, con `StoredService` y `StoredSession`. El reloj arranca el 3 de enero de 2027 a las 9:00 y avanza con el tiempo real.
- `FloatingPrompts.swift`: preguntas reales sin ventana madre. Lo usa CloseGuard.
- `SheetStand.swift`: doble del servidor de ventanas para cuando no hay pantalla (ver `paridad.md`).
- `FakePorts.swift`: salidas `monitor` y `tablet`, y la posibilidad de trabar (`stick`) o romper (`broken`) una salida.

## Lo que falta

En `apps/presenter/test/features/projection`, por traducir:

- `output_cards_fit_test.dart`
- `output_cards_test.dart`
- `output_device_test.dart` (el widget; la lógica ya está en DisplayTests)
- `output_image_shade_test.dart`
- `output_previews_test.dart`
- `output_text_size_test.dart`
- `outputs_panel_test.dart`
- `projection_screen_test.dart`

Los 17 archivos de `apps/presenter/test/features/service_plan`, todos por traducir. Para ellos ya está `ServiceApp`.

Después, el resto de `apps/presenter/test`, unos 781 tests en 86 archivos, más el recorrido de integración y los de estrés de `docs/arquitectura.md`.

Al final, con todo en verde:

1. Correr la suite completa (`tool/test.sh`).
2. Actualizar `docs/paridad.md`.
3. Crear la app y probarla en la iMac.

## Preguntas abiertas para el equipo

1. ¿Se queda este mensaje, que inventé yo: «No se pudo copiar la biblioteca de la otra versión. La app empieza vacía.»?
2. ¿Qué texto se muestra si la biblioteca de Electron tiene un esquema anterior al 11?
3. La carpeta de recursos: ¿se queda en `~/dev` como en Flutter, o es una carpeta propia copiada de la de Electron, como dice `docs/datos.md`?
