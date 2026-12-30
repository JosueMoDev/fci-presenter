# 025 - Salidas atascadas

Estado: **bug registrado el 2026-12-30, sin corregir. Falta confirmar la causa en la app real y aprobar la spec**

Afecta a las specs 001 y 003, y al principio «Lo que está en vivo no se interrumpe».

## Problema

Observado por el equipo con la app ejecutada con `flutter run`: al reiniciarla con `R` con salidas abiertas, sus ventanas no se cierran. Al pulsar **Proyectar**, no proyecta ni deja de proyectar, y la salida queda atascada.

El reinicio con `R` solo existe en desarrollo. Aun así, la app no debe dejar ventanas que ya no controla. Al buscar la causa apareció otro riesgo, que sí podría darse durante un culto: una ventana que no responde bloquea los botones de todas las pantallas.

## Lo que se sabe

Comprobado con un test temporal, el 2026-12-30:

- Si abrir o cerrar una salida no termina, los botones de todas las pantallas quedan desactivados. Siguen así tras desconectar y reconectar, y diez minutos después.

Comprobado leyendo el código:

- `R` reinicia la parte de Dart, que olvida qué salidas estaban abiertas. Las ventanas nativas y `OutputPlacer` siguen vivos, y al arrancar de nuevo nuestro código no les pide cerrarse. Es la causa más probable de lo observado.
- `OutputsNotifier.toggle` marca `isBusy` y solo lo quita cuando la ventana responde. No tiene límite de tiempo.
- `WindowDisplayGateway` espera sin límite a que el plugin cierre la ventana y a que se dibuje un fotograma. Solo la creación tiene un límite, de 5 segundos.
- `_succeeds` solo atrapa `Exception`. Un `Error` también dejaría `isBusy` activo.
- Al desconectar una pantalla, su ventana se oculta pero no se cierra, y la pantalla sigue contando como abierta. Es a propósito, para recuperarla al reconectar.
- Si macOS le da otro identificador al reconectarla, la app la toma como nueva y la ventana anterior queda oculta sin que nadie la cierre.

## Lo que falta confirmar

- Por qué la salida nueva no se ve o no responde después de `R`: si la tapa la ventana anterior o si el plugin no termina de abrirla.
- Si algo parecido pasa sin `R`: al desconectar el cable, apagar la pantalla, suspender la Mac o cortarse Sidecar.

### Pasos para reproducirlo

1. Ejecutar la app con `flutter run` y proyectar en el PA278QV y en Sidecar.
2. Pulsar `R` en la terminal.
3. Mirar si las ventanas siguen en las pantallas y qué dicen las tarjetas.
4. Pulsar **Proyectar** y anotar si el botón queda gris.

## Comportamiento propuesto

- Abrir o cerrar una salida termina siempre: bien, o con el aviso «No se pudo cambiar la salida».
- Una pantalla atascada no bloquea los botones de las demás.
- Después de un fallo se puede volver a intentar sin reiniciar la app.
- Al arrancar, la app cierra cualquier ventana de salida que haya quedado de antes.
- Al cerrar la app no queda ninguna ventana de salida.

## Criterios propuestos

- CA-01: si abrir o cerrar no responde en 5 segundos, aparece el aviso y el botón vuelve a funcionar.
- CA-02: mientras una pantalla espera, las demás se pueden abrir y cerrar.
- CA-03: un error inesperado al abrir o cerrar tampoco deja los botones desactivados.
- CA-04: tras desconectar y reconectar una pantalla, dejar de proyectar y proyectar funcionan a la primera.
- CA-05: si una pantalla vuelve con otro identificador, no queda ninguna ventana suya abierta u oculta.
- CA-06: al cerrar la app con salidas abiertas, sus ventanas y su proceso terminan.
- CA-07: ninguno de estos casos cambia lo que está en vivo en las demás pantallas.
- CA-08: tras reiniciar con `R` con las dos salidas abiertas, sus ventanas se cierran, las tarjetas dicen «Sin proyectar» y Proyectar funciona a la primera.
- CA-09: en la app real, los pasos para reproducirlo salen bien con el PA278QV y Sidecar.

## Pruebas propuestas

| Dónde | Qué comprueba |
|---|---|
| `packages/display`, con el canal nativo simulado | Al arrancar se pide cerrar las salidas anteriores. Una respuesta que no llega o un error terminan en fallo, no en espera |
| `apps/presenter`, con una pasarela que no responde | Los botones vuelven a funcionar y las demás pantallas no se bloquean |
| `integration_test/real_outputs_check.dart`, con pantallas reales | Con una salida abierta, simula un arranque nuevo, comprueba que no queda ninguna ventana y vuelve a proyectar |
| A mano | Pulsar `R` con las dos salidas abiertas |

## Límite

Termina cuando ninguna pantalla puede dejar atascados los botones, y cerrar la app no deja ventanas.

## Fuera de alcance

- Abrir solas las salidas al iniciar la app.
- Cambiar el plugin de ventanas. Si la causa está en él y no se puede evitar, se propone un ADR.
