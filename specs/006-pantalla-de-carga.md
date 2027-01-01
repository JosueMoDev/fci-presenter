# 006 - Pantalla de carga

Estado: **terminada, probada en la app real el 2026-12-29**

## Problema

La primera vez que se entra a la Biblia, el buscador tarda 1 o 2 segundos en aparecer. Lo mismo pasa al usar cada versión por primera vez. Durante el culto esa espera estorba.

## Comportamiento

- Al abrir la app aparece el logo de la llama, en gris, con el nombre FCI PRESENTER sobre el fondo oscuro.
- La llama se llena de morado, de abajo hacia arriba, según lo que ya cargó. El avance es real, no una animación de tiempo fijo.
- Se cargan la última sesión, Mi servicio y todas las versiones de la Biblia que tenga la app. Las versiones se cargan a la vez.
- Cuando la llama se llena, aparece el panel del operador. No hay esperas agregadas, salvo el final del llenado.
- La app espera a que todo termine, aunque la computadora sea lenta. Si la carga pasa de 3 minutos, el panel se abre con el aviso de que la Biblia sigue cargando, y lo que falta continúa sin interrumpir.
- Un error no espera los 3 minutos: si algo no se puede cargar, se sigue con lo demás, el panel se abre y el error se explica en su pestaña, como hoy.
- Las teclas de proyección no hacen nada mientras se ve la carga.

## Logo

- Es un SVG con dos trazos y un solo color, guardado en el proyecto.
- La app lo dibuja con las herramientas de Flutter, sin agregar dependencias.

## Criterios

- CA-01: al terminar la carga, la Biblia muestra su buscador desde el primer clic.
- CA-02: cambiar de versión por primera vez no vuelve a leer ni a preparar su archivo.
- CA-03: el llenado avanza con cada parte cargada, nunca retrocede y termina completo.
- CA-04: antes de 3 minutos la app sigue esperando; al cumplirlos, el panel se abre con el aviso y la carga continúa.
- CA-05: si una versión está dañada, el panel se abre y las demás versiones funcionan.
- CA-06: la pantalla de carga aparece solo en la ventana del operador, nunca en las salidas.
- CA-07: mientras se ve la carga, ninguna tecla cambia lo que está en vivo.
- CA-08: con las cuatro versiones actuales, el panel aparece en menos de 3 segundos en la Mac del equipo.

## Límite

Esta spec termina cuando la app abre con la llama y la Biblia queda lista. Solo cambia el arranque.

## Fuera de alcance

- Usar el logo como ícono de la app o en otras pantallas.
- Cambiar el lector, el buscador o los archivos de la Biblia.
- Sonidos, mensajes de bienvenida y opciones para configurar la carga.

## Datos medidos

Con las cuatro versiones, en la Mac del equipo: una tras otra, 4,0 segundos; a la vez, 1,5 segundos. Tenerlas todas listas usa cerca de 100 MB de memoria.

En la app real, en la Mac del equipo, el panel apareció en 2 segundos (CA-08).
