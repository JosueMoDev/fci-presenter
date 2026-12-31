# 030 - Versión para High Sierra

Estado: **implementada el 2026-12-30**. Abre y funciona bien. Falta el ensayo completo en la iMac (CA-11 a CA-13)

## Problema

La iMac Intel de la iglesia se queda en macOS 10.13.6. La app usa Flutter 3.50, cuyo motor para Mac exige macOS 12, así que ahí no abre. Hace falta un instalador para esa iMac sin dejar Flutter 3.50 ni mantener otra app.

## Comportamiento

- Hay un segundo instalador, solo para Intel con macOS 10.13 o superior. La app para macOS 12 o superior sigue como está.
- La versión de High Sierra tiene los mismos módulos, textos, teclas y reglas. Lo que dicen las demás specs vale también para ella, salvo lo que se indica aquí.
- Funciona sin internet y no hace ninguna conexión.
- Guarda la biblioteca con el mismo formato: `~/Library/Application Support/FCI Presenter/library.sqlite`, en la carpeta del usuario. La otra versión la guarda dentro de `~/Library/Containers/org.fraternidadcristiana.presenter/Data/`. Una biblioteca copiada desde la otra versión, con las dos apps cerradas, se abre sin convertirla.

### Diferencias aceptadas

- La letra del panel y de la proyección es Inter, incluida en la app, porque la del sistema no está disponible. La letra con serifa es Georgia, la que trae macOS.
- La carpeta de imágenes se elige de nuevo en esa iMac.
- La primera vez se abre con clic derecho > Abrir, porque no está notarizada.
- Puede tardar más en abrir y usar más memoria.

### Salidas

- Cada salida cubre toda su pantalla, sin barra de menús, sin Dock y sin quitarle el teclado al operador.
- Si una salida falla, se cierra o no responde, las demás y el panel continúan.
- Una salida que se abre muestra desde el primer momento lo que le toca. Nunca muestra lo de otra, ni un instante (spec 029).

## Criterios

- CA-01: el instalador se copia a la iMac con macOS 10.13.6, se instala y abre, sin instalar nada más.
- CA-02: canciones, anuncios, Biblia, Mi servicio y ajustes se guardan y siguen ahí al volver a abrir.
- CA-03: la búsqueda ignora mayúsculas, tildes y signos, igual que en la otra versión.
- CA-04: una biblioteca creada en la otra versión se abre con todo su contenido.
- CA-05: la app detecta conectar y desconectar pantallas, y solo ofrece las externas.
- CA-06: la salida cubre toda su pantalla y el teclado sigue en el panel.
- CA-07: una salida recibe solo su contenido, su fondo, su tema, su tamaño de texto y su degradado.
- CA-08: cerrar una salida o que falle no cambia las demás.
- CA-09: elegir la carpeta, agregar, usar y borrar imágenes funciona como en la spec de imágenes.
- CA-10: el botón de cerrar y `⌘Q` piden confirmar cuando corresponde.
- CA-11: del clic al fragmento en pantalla, menos de 100 ms de mediana en la iMac.
- CA-12: en la iMac, la búsqueda, la lectura de Biblias y guardar no detienen la salida.
- CA-13: tras un ensayo de una hora en la iMac, la memoria se estabiliza y ninguna salida se cierra.
- CA-14: la app no intenta ninguna conexión a internet.
- CA-15: la versión para macOS 12 o superior no cambia: sus tests siguen en verde sin modificarlos.
- CA-16: un solo comando genera el instalador.

## Límite

Termina cuando se opera un ensayo completo en la iMac con High Sierra, con la app instalada desde su `.dmg`.

## Fuera de alcance

- Versión web o abrir la app en un navegador.
- Windows y Linux con Electron.
- Actualizaciones automáticas, notarización y sincronizar bibliotecas entre computadoras.
- Otras funciones nuevas.

## Etapas

Cada una se puede probar en la iMac antes de seguir.

1. La app real abre, con la base de datos y la Biblia, y el panel completo.
2. Las salidas en las pantallas externas.
3. La carpeta de imágenes y los fondos.
4. Ensayo completo y mediciones.
