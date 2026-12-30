# 025 - Salidas atascadas

Estado: **terminada, probada en la app real el 2026-12-30**

Afecta a las specs 001 y 003, y al principio «Lo que está en vivo no se interrumpe».

## Problema

Observado por el equipo con la app ejecutada con `flutter run`: al recargarla, la ventana de la app se cerró, pero las de proyección quedaron abiertas. Al volver, **Proyectar** no proyectaba ni dejaba de proyectar.

Lo que se espera, en pruebas y en la app real: **si la app se cierra por cualquier razón, sus ventanas de proyección se cierran con ella. Al volver a abrirla, ninguna pantalla está proyectando** y el operador pulsa Proyectar en cada una.

Al buscar la causa apareció otro riesgo, que sí podría darse durante un culto: una ventana que no responde bloquea los botones de todas las pantallas.

## Lo que se sabe

Comprobado con un test temporal, el 2026-12-30:

- Si abrir o cerrar una salida no termina, los botones de todas las pantallas quedan desactivados. Siguen así tras desconectar y reconectar, y diez minutos después.

Comprobado leyendo el código, el nuestro y el del plugin:

- `R` reinicia la parte de Dart, que olvida qué salidas estaban abiertas. `OutputPlacer`, la parte nativa, sigue viva y conserva sus ventanas. Nadie le avisa del reinicio.
- En desarrollo, el plugin intenta cerrar las ventanas que quedaron. Aunque lo logre, `OutputPlacer` no se entera y las conserva.
- Con cualquier cambio de pantallas, `OutputPlacer` vuelve a mostrar al frente todas las ventanas que conserva. Una ventana vieja, ya sin control, puede quedar encima de la nueva.
- Si la ventana del operador se cierra sin pasar por la salida normal de la app, nada cierra las de proyección. La app sigue viva, porque macOS solo la termina al cerrarse la última ventana.
- Si el proceso termina, por un fallo o a la fuerza, macOS cierra todas sus ventanas. Ese caso no necesita código.
- `OutputsNotifier` desactiva todos los botones con un solo `isBusy`, que solo se quita cuando la ventana responde. No tiene límite de tiempo.
- `WindowDisplayGateway` solo pone límite a la creación de la ventana, de 5 segundos. Colocarla, esperar su primer fotograma y cerrarla no lo tienen.
- `_succeeds` solo atrapa `Exception`. Un `Error` también dejaría los botones desactivados.

## Causa

Las ventanas de proyección no dependen de la del operador ni del arranque de la app, así que pueden quedar solas. Después, la ventana vieja que `OutputPlacer` conserva tapa a la nueva, y los botones actúan sobre la que no se ve. Se dedujo del código. Con la corrección, la prueba con pantallas reales sale bien.

## Comportamiento

- Si la ventana del operador se cierra, por la razón que sea, se cierran todas las de proyección y la app termina.
- Al arrancar, la app cierra las ventanas de salida que hayan quedado de antes, sin tocar la del operador. Todas las tarjetas empiezan en «Sin proyectar», y ninguna pantalla se abre sola.
- Abrir o cerrar una salida termina siempre en 5 segundos o menos: bien, o con el aviso «No se pudo cambiar la salida», que ya existe.
- Si al abrir se agota el tiempo, esa ventana se cierra, y si aparece más tarde no se muestra. La tarjeta queda en «Sin proyectar».
- Si al cerrar se agota el tiempo, la ventana se cierra a la fuerza. La pantalla deja de mostrarla desde el primer momento, como hoy.
- Después de un fallo se puede volver a intentar sin reiniciar la app.
- Mientras una pantalla espera, solo su botón se desactiva.

## Criterios

- CA-01: si abrir o cerrar no responde en 5 segundos, aparece el aviso y el botón vuelve a funcionar.
- CA-02: mientras una pantalla espera, las demás se pueden abrir y cerrar.
- CA-03: un error inesperado al abrir o cerrar da el aviso y no deja botones desactivados.
- CA-04: una ventana que termina de abrirse después del límite se cierra sola, y volver a pulsar Proyectar abre una sola.
- CA-05: al arrancar se piden cerrar las salidas anteriores antes de publicar las pantallas conectadas. Si esa petición falla, la app arranca igual.
- CA-06: en la app real, tras `R` con el PA278QV y Sidecar abiertos, sus ventanas se cierran, las tarjetas dicen «Sin proyectar», y proyectar y dejar de proyectar funcionan a la primera en las dos.
- CA-07: al desconectar y reconectar una pantalla que proyectaba, recupera lo que está en vivo, como hoy, y su botón funciona.
- CA-08: ninguno de estos casos cambia lo que está en vivo en las demás pantallas.
- CA-09: en la app real, al salir con `⌘Q`, con el botón rojo o con `q` en la terminal, con salidas abiertas, no queda ninguna ventana ni el proceso «presenter».
- CA-10: si la ventana del operador se cierra sin pasar por la salida normal, se cierran las de proyección y la app termina.
- CA-11: al abrir la app de nuevo, ninguna pantalla está proyectando, aunque lo estuviera al cerrarse.

## Pruebas

| Dónde | Criterios |
|---|---|
| `packages/display`, con el canal nativo simulado | CA-01, CA-03 y CA-05 |
| `apps/presenter`, con una pasarela que no responde o falla | CA-01, CA-02, CA-03, CA-07, CA-08 y CA-11 |
| `integration_test/real_outputs_check.dart`, con pantallas reales | Con las salidas abiertas simula un arranque nuevo, comprueba que no queda ninguna ventana y vuelve a proyectar. También abre y cierra dos a la vez. Al final cierra la ventana del operador con las salidas abiertas, para CA-10 |
| A mano | CA-06, CA-07, CA-09 y CA-11, porque una prueba no puede pulsar `R`, desconectar un cable ni mirar el proceso después de cerrarse |

CA-04 se prueba en `packages/display` si el plugin se puede simular sin ventanas. Si no, queda cubierto por revisión y se dirá.

## Límite

Termina cuando ninguna pantalla puede dejar atascados los botones, y ni reiniciar ni cerrar la app deja ventanas.

## Fuera de alcance

- Volver a abrir solas las salidas al iniciar la app.
- Una pantalla que vuelve con otro identificador. Su ventana anterior queda oculta, no se ve en ninguna parte y se cierra al salir de la app.
- Cambiar el plugin de ventanas. Si la causa está en él y no se puede evitar, se propone un ADR.

## Decisiones técnicas

- `OutputPlacer` recibe una orden nueva, `reset`, que olvida y cierra sus ventanas. `WindowDisplayGateway` la envía antes de pedir las pantallas.
- `OutputPlacer` observa el cierre de la ventana del operador. Al ocurrir, cierra las suyas y termina la app.
- El límite de 5 segundos vive en `WindowDisplayGateway`. `OutputsNotifier` guarda qué pantallas esperan, en lugar de un solo `isBusy`, y también resiste un error de la pasarela.
- El contrato `DisplayGateway` no cambia, ni hay dependencias nuevas.

## Riesgo

- Cerrar una ventana desde la parte nativa sin pasar por el plugin podría dejar su registro interno desactualizado. Por eso solo se hace al arrancar y cuando el cierre normal no responde, y la prueba con pantallas reales lo cubre.
