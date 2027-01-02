# ADR 0002 - Qué SQLite usar

Estado: **propuesto**. Se confirma al probar la app en la iMac.

## Contexto

La biblioteca que se copia de Electron tiene la tabla `song_search`, creada con una opción de SQLite 3.27. El SQLite de macOS 10.13 es anterior; su versión exacta se confirma en la iMac. Leer las demás tablas debería funcionar, pero escribir en `song_search` no.

Esa tabla se llena, pero ninguna versión la consulta ya: la búsqueda va en memoria (spec 052 de la raíz).

## Decisión

Se usa el SQLite de macOS y no se toca `song_search`. Una biblioteca nueva se crea sin esa tabla.

## Opciones

1. **El SQLite del sistema, sin tocar `song_search`.** Es lo nativo y no agrega nada. La tabla queda desactualizada: si un día se lleva la biblioteca de vuelta a Flutter, habría que volver a llenarla.
2. **Incluir el código de SQLite en la app.** La misma versión en todas partes y el mismo formato completo. Es de dominio público, pero es una pieza externa que hay que fijar y compilar.

## Consecuencias

- Funciona sin depender de la versión exacta de la iMac.
- Una biblioteca de esta versión no se puede abrir en Flutter sin volver a crear y llenar `song_search`.
- Si en la iMac falla la lectura o la escritura de otra tabla, se pasa a la opción 2. Solo cambia `Infrastructure`.
