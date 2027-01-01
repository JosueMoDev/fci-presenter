# 029 - Proyectar en una pantalla

Estado: **terminada el 2026-12-30**. Probada en la app real. Falta Intel, en la prueba general del MVP

## Problema

Todas las pantallas encendidas muestran lo mismo. Hay cosas que la congregación no debe ver y que sí necesitan los músicos o el pastor, como un aviso o una nota.

## Comportamiento

**Regla:** todas las pantallas muestran lo mismo, salvo que el operador diga explícitamente a cuál va algo.

Proyectar sigue como está: va a todas las pantallas encendidas. Esto es un agregado.

### Proyectar en…

- En Mi servicio, cada elemento con botón Proyectar tiene al lado un botón «Proyectar en…». `⌘P` hace lo mismo con el elemento marcado (spec 028).
- Solo está disponible con dos o más pantallas proyectando. Si no, el botón no aparece y `⌘P` no hace nada.
- Abre una ventana pequeña con el nombre de lo que se va a proyectar y las opciones: «Todas las pantallas», elegida al abrir, y cada pantalla que está proyectando, con su nombre y su ícono.
- Se elige una sola opción. `↓` y `↑` la cambian, Enter proyecta y Escape cancela. Abrir la ventana o cambiar de opción no proyecta nada.
- «Todas las pantallas» hace lo mismo que Proyectar y, además, devuelve a lo general las que estaban aparte.
- Nunca enciende una pantalla. Si la elegida se apaga o se desconecta con la ventana abierta, su opción desaparece y vuelve a quedar elegida «Todas las pantallas», pero hay que confirmar de nuevo.

### Una pantalla aparte

- La pantalla elegida muestra ese contenido. Las demás no cambian.
- Se queda así hasta que el operador la devuelva. Proyectar, las flechas, los números, Limpiar y Solo fondo actúan solo sobre lo general y no la tocan.
- Su tarjeta dice «Aparte:» y el nombre del contenido, y tiene un botón «Volver a lo general»: el ícono de «Proyectar en…» con una línea encima, en la fila de «Dejar de proyectar». Si el contenido tiene varias líneas, también Anterior y Siguiente.
- El resumen «En vivo:» del panel y el borde «En vivo» de Mi servicio son siempre de lo general.
- Usa el fondo, el tema, el tamaño del texto y el degradado que ya tenía.
- Apagarla la devuelve a lo general. Si se desconecta y regresa, conserva lo suyo.
- No se guarda: al volver a abrir la app no hay ninguna pantalla aparte.

### Lo que nunca debe pasar

- Lo enviado a una sola pantalla no aparece en otra, ni un instante: tampoco al encender, apagar, conectar o desconectar pantallas, ni al volver a abrir la app.

## Criterios

- CA-01: con menos de dos pantallas proyectando no hay botón «Proyectar en…» y `⌘P` no hace nada.
- CA-02: la ventana abre con «Todas las pantallas» elegida y lista solo las que están proyectando.
- CA-03: abrir, recorrer y cancelar no cambia ninguna pantalla.
- CA-04: elegir una pantalla cambia solo esa.
- CA-05: «Todas las pantallas» proyecta en todas y no deja ninguna aparte.
- CA-06: Proyectar, las flechas, los números, Limpiar y Solo fondo no cambian una pantalla aparte.
- CA-07: la tarjeta dice qué tiene aparte y «Volver a lo general» muestra lo que está en vivo en ese momento.
- CA-08: Anterior y Siguiente de la tarjeta mueven solo esa pantalla y se detienen en los extremos.
- CA-09: encender, apagar, conectar o desconectar pantallas nunca muestra en otra lo enviado a una sola.
- CA-10: al volver a abrir la app no queda ninguna pantalla aparte ni se recupera su contenido como lo general.
- CA-11: si la pantalla elegida desaparece con la ventana abierta, no se proyecta nada hasta confirmar de nuevo.
- CA-12: sin usar «Proyectar en…», todo funciona como antes.
- CA-13: la ventana se usa completa con el teclado y el lector anuncia sus opciones.

## Límite

Termina cuando el operador manda un elemento de Mi servicio a una sola pantalla, y la devuelve, sin que las demás cambien.

## Fuera de alcance

- Elegir dos o más pantallas sin que sean todas.
- «Proyectar en…» desde Música, Biblia o Anuncios.
- Pantallas con un papel fijo, como «músicos» o «pastor», o un fondo distinto en cada una.

## Decisiones técnicas

- `core` no cambia: el estado propio de una pantalla es otro `ProjectionState`, con los mismos comandos.
- Un notifier en `presenter` guarda qué pantallas están aparte. Cada salida y su vista previa muestran lo suyo o, si no hay, lo general. Leen los notifiers directamente: un proveedor calculado puede no avisar a todas las ventanas.
- Se actualizó la regla «Todas muestran lo mismo» en `docs/producto.md`, y `docs/proyeccion.md`.

## Decidido

- Proyectar normal respeta la pantalla aparte (2026-12-30). Se prueba así; si no convence en la app real, Proyectar pasará a reemplazar también lo que esté aparte.
