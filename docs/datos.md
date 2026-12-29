# Datos y búsqueda

## Modelo

| Entidad | Relaciones |
|---|---|
| `Song` | Título, letra, artistas, géneros y temas |
| `SongLine` | Número y texto. Se obtiene de la letra; no se edita por separado |
| `Artist`, `Genre`, `Topic` | Muchos a muchos con `Song` |
| `Announcement` | Título, texto y último día de vigencia. El tema visual llega con los temas |
| `ServicePlan` | Fecha y elementos ordenados, que apuntan a una canción, un versículo o un anuncio |
| `ImportantDate` | Nombre, fecha, tipo y repetición |
| `BibleVersion` | Proveedor, idioma, atribución y permisos |
| `Verse` | Versión, libro, capítulo, número y texto |
| `Theme` | Fondo, tipografía y composición |

- Los nombres de artistas, géneros y temas se guardan con cada canción, en una sola tabla.
- La base está en la carpeta de datos de la app de cada sistema, en `FCI Presenter/library.sqlite`.
- Los libros se identifican con códigos USFM (`JHN`, `1CO`).
- Identificadores UUID, para poder importar y exportar sin choques.
- Toda migración tiene un test que parte del esquema anterior con datos.

## Búsqueda

- Índice FTS5 por canción, con la letra completa, y por versículo guardado. Una frase se encuentra aunque abarque dos líneas.
- Ignora mayúsculas, tildes y signos: `corazon` encuentra `corazón`.
- Acepta palabras incompletas mientras se escribe.
- Orden de relevancia: título, artista, letra.
- Cada búsqueda nueva cancela la anterior.
