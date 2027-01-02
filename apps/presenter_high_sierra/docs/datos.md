# Datos

El modelo es el de `docs/datos.md` de la raíz. Las tablas son las del esquema 11 de `packages/infrastructure/lib/src/database/library_database.dart`.

## Dónde se guarda

`~/Library/Application Support/FCI Presenter High Sierra/library.sqlite`

Cada versión tiene su propia biblioteca. Un cambio en una no aparece en las otras.

## Primera vez

- Si no hay biblioteca propia y existe la de Electron (`~/Library/Application Support/FCI Presenter/library.sqlite`), se copia y se trabaja sobre la copia.
- La original se abre solo para leer y nunca se cambia. Se copia con la función de respaldo de SQLite, no copiando el archivo, para incluir lo que aún no se ha escrito en él.
- La copia se hace en un archivo temporal y se renombra al terminar. Si falla, no queda una biblioteca a medias: se explica y se puede empezar vacía.
- Si la de Electron tiene un esquema menor que 11, se pide abrir antes la app de Electron, que la actualiza. Si es mayor, no se abre.
- Los archivos del servicio y los fondos no están en la base, sino en la carpeta de imágenes. Esta versión usa su propia carpeta de datos y copia ahí los que necesita de la de Electron. Así borrar un archivo en una no afecta a la otra.

## Reglas

- Se usa la API en C de SQLite detrás de un tipo propio pequeño. El resto de `Infrastructure` no llama a `sqlite3_…`.
- Todo valor entra con parámetros. Nunca se arma SQL pegando texto.
- Los cambios de varias tablas van en una transacción.
- `PRAGMA foreign_keys = ON` en cada conexión.
- El esquema no cambia por decisión de esta versión. Si Flutter lo cambia, se anota en `paridad.md` y se decide.
- Los JSON guardados en la base conservan las claves de Dart.

## El SQLite de High Sierra es viejo

La versión del sistema es anterior a varias funciones que usa Flutter. Se escribe para que funcione con ella:

- No se usa `ON CONFLICT … DO UPDATE` (SQLite 3.24), funciones de ventana (3.25) ni `RETURNING` (3.35).
- La tabla `song_search` se creó con `remove_diacritics 2` (3.27). Una versión anterior no puede escribir en ella, y Flutter la escribe al guardar o borrar una canción. Aquí no se toca (ADR 0002).

## Búsqueda

En memoria, igual que `SongIndex` y el índice de la Biblia en Dart. No depende de FTS5.
