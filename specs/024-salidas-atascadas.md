# 024 - Salidas atascadas

Estado: **bug registrado el 2026-12-30, sin corregir. Falta confirmar la causa en la app real y aprobar la spec**

Afecta a las specs 001 y 003, y al principio «Lo que está en vivo no se interrumpe».

## Problema

Observado por el equipo en la app real: al cerrarse una pantalla o la app con salidas abiertas, la ventana de la salida no siempre se cierra. Al volver y pulsar **Proyectar**, no proyecta ni deja de proyectar, y la salida queda atascada.

Durante un culto, el operador se quedaría sin poder abrir ni cerrar ninguna pantalla.

## Lo que se sabe

Comprobado con un test temporal, el 2026-12-30:

- Si abrir o cerrar una salida no termina, los botones de todas las pantallas quedan desactivados. Siguen así tras desconectar y reconectar, y diez minutos después.

Comprobado leyendo el código:

- `OutputsNotifier.toggle` marca `isBusy` y solo lo quita cuando la ventana responde. No tiene límite de tiempo.
- `WindowDisplayGateway` espera sin límite a que el plugin cierre la ventana y a que se dibuje un fotograma. Solo la creación tiene un límite, de 5 segundos.
- `_succeeds` solo atrapa `Exception`. Un `Error` también dejaría `isBusy` activo.
- Al desconectar una pantalla, su ventana se oculta pero no se cierra, y la pantalla sigue contando como abierta. Es a propósito, para recuperarla al reconectar.
- Si macOS le da otro identificador al reconectarla, la app la toma como nueva y la ventana anterior queda oculta sin que nadie la cierre.

## Lo que falta confirmar

- Qué espera es la que no termina en la app real. Lo anterior explica el síntoma, pero no demuestra que sea la causa.
- Si pasa al desconectar el cable, al apagar la pantalla, al suspender la Mac o al cortarse Sidecar.
- Si al cerrar la app con `⌘Q` el proceso anterior sigue vivo y deja su ventana en la pantalla. Un proceso nuevo empieza sin salidas abiertas, así que ese caso tendría otra causa.

### Pasos para reproducirlo

1. Proyectar en el PA278QV y en Sidecar.
2. Cortar una de las dos: cable, apagado, suspensión o Sidecar. Anotar cuál.
3. Volver a conectarla y mirar si su botón está gris, y si también lo está el de la otra.
4. Pulsar el botón y anotar qué pasa.
5. Repetir cerrando la app con `⌘Q`. Antes de abrirla de nuevo, mirar en el Monitor de Actividad si sigue «presenter».

## Comportamiento propuesto

- Abrir o cerrar una salida termina siempre: bien, o con el aviso «No se pudo cambiar la salida».
- Una pantalla atascada no bloquea los botones de las demás.
- Después de un fallo se puede volver a intentar sin reiniciar la app.
- Al cerrar la app no queda ninguna ventana de salida.

## Criterios propuestos

- CA-01: si abrir o cerrar no responde en 5 segundos, aparece el aviso y el botón vuelve a funcionar.
- CA-02: mientras una pantalla espera, las demás se pueden abrir y cerrar.
- CA-03: un error inesperado al abrir o cerrar tampoco deja los botones desactivados.
- CA-04: tras desconectar y reconectar una pantalla, dejar de proyectar y proyectar funcionan a la primera.
- CA-05: si una pantalla vuelve con otro identificador, no queda ninguna ventana suya abierta u oculta.
- CA-06: al cerrar la app con salidas abiertas, sus ventanas y su proceso terminan.
- CA-07: ninguno de estos casos cambia lo que está en vivo en las demás pantallas.
- CA-08: en la app real, los pasos para reproducirlo salen bien con el PA278QV y Sidecar.

## Límite

Termina cuando ninguna pantalla puede dejar atascados los botones, y cerrar la app no deja ventanas.

## Fuera de alcance

- Abrir solas las salidas al iniciar la app.
- Cambiar el plugin de ventanas. Si la causa está en él y no se puede evitar, se propone un ADR.
