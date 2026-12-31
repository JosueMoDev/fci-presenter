# ADR 0002 - Electron para High Sierra

Estado: **aprobado el 2026-12-30**

## Contexto

La iMac de la iglesia se queda en macOS 10.13.6. El motor de Flutter 3.50.4 para Mac exige macOS 12, igual que `multiview_desktop` y `file_selector_macos`. El último Flutter estable que admite 10.13 es de la serie 3.3, de 2022, con un Dart que no entiende la sintaxis del proyecto.

El prototipo `spikes/high-sierra` compila Flutter 3.50.4 para web y lo ejecuta en Electron 26. En la Mac con M1, mediante Rosetta, dio 58 cuadros por segundo y una mediana de unos 22 ms del clic a la salida.

## Propuesta

La versión de High Sierra es la misma app compilada para web, dentro de Electron.

| Pieza | Versión | Para qué |
|---|---|---|
| Electron | 26.6.10, Intel | Ventanas, pantallas y archivos. Es la última serie que admite macOS 10.13 |
| better-sqlite3 | 11.10.0, compilado para Electron 26 Intel | SQLite con FTS5, con el mismo formato de archivo que la app nativa |

- Se descargan de sus publicaciones oficiales, con su suma fijada en el script. No se usan npm ni pnpm.
- `core` no cambia.
- Otra entrada, `main_electron.dart`, conecta los puertos con otras implementaciones. La entrada actual no cambia.
- `infrastructure` y `display` exponen una segunda biblioteca para Electron, sin `dart:io`, `dart:ffi` ni el plugin de ventanas.
- Las tablas, migraciones y consultas de drift se reutilizan. Solo cambia quién ejecuta el SQL.
- Cada salida es una ventana con su propio Flutter. El panel es el único dueño del estado y le envía lo que debe dibujar, en JSON. `docs/proyeccion.md` ya preveía este cambio.
- El código de Electron vive en `apps/presenter/electron` y no tiene reglas de negocio.
- La página no tiene acceso a Node. Solo puede pedir acciones de una lista cerrada, y toda conexión a internet se bloquea.

## Alternativas

- **Bajar a Flutter 3.3:** obliga a reescribir la app y a mantener dos.
- **SQLite en WebAssembly:** evita la pieza nativa, pero guarda la base dentro del navegador. No se podría copiar ni respaldar como un archivo.
- **Un solo Flutter para todas las ventanas:** evita enviar el estado, pero una falla o demora del panel afectaría las salidas.
- **Actualizar macOS o proyectar desde otra Mac:** no requiere código. Se descartó porque la iMac se queda en High Sierra.

## Consecuencias

- Electron 26 y su Chromium no reciben parches de seguridad. Se acepta porque la app no abre contenido de internet.
- Cambiar ventanas, archivos o base de datos exige probar las dos versiones.
- Un paquete nuevo que no funcione en web no se puede usar en `presenter` sin una alternativa.
- Donde la app usaba `dart:io` o `Isolate` fuera de `bootstrap/`, un archivo por plataforma elige la implementación al compilar.
- Las Biblias se leen en el hilo del panel. Las salidas no se detienen, porque tienen su propio proceso.
- Las reglas de la carpeta de imágenes existen dos veces: en Dart y en `electron/image_folder.cjs`. Un cambio va en las dos.
- La letra se ve distinta a la de la versión nativa.
- Cuando la iMac se reemplace o se actualice, esta versión se borra sin tocar el resto.
