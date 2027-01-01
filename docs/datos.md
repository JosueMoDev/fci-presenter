# Datos y búsqueda

## Modelo

| Entidad | Relaciones |
|---|---|
| `Song` | Título, letra, artistas, géneros y temas. Su fondo, si tiene uno, va en una tabla aparte: una animación con su ritmo, imágenes por nombre de archivo, o las dos. Se borra con la canción (spec 050) |
| `SongLine` | Número y texto. Se obtiene de la letra; no se edita por separado |
| `Artist`, `Genre`, `Topic` | Muchos a muchos con `Song` |
| `Announcement` | Texto, y un título que sale de su primera línea. Las columnas de tipo y vigencia siguen en la tabla, sin uso, para no migrar (spec 041) |
| `ServicePlan` | Texto de bienvenida, tema, trato y nombre de quien predica, diseño de la tarjeta, los puntos de la predicación con su formato, sus subpuntos y su forma de proyectarse (spec 053), el mensaje y los nombres de las visitas y si pasan solos, y elementos ordenados, que apuntan a una canción, uno o varios versículos seguidos, o un anuncio. La lectura inicial es uno de ellos. Un archivo guarda ahí su título y sus páginas |
| `ImportantDate` | Nombre, fecha, tipo y repetición |
| `BibleVersion` | Viene de los archivos JSON de la app. No está en la base |
| `BibleChapter` | Versión, libro, número y bloques de títulos y versículos. Tampoco está en la base |
| `AppSettings` | Versión de la Biblia por defecto, `ProjectionTheme`, apariencia del panel, ubicación de la carpeta de imágenes, y tamaño del texto e intensidad del degradado de cada pantalla. Se guarda aparte de la sesión. También el tiempo del temporizador y si la chicharra está en silencio, y la animación elegida, pero no si está encendida |
| `ProjectionTheme` | Letra, grosor, tamaño máximo, color, alineación y sombra. El fondo va en la sesión: el nombre de un color o el de una imagen, sin su ruta |

- Los nombres de artistas, géneros y temas se guardan con cada canción, en una sola tabla.
- Los archivos del servicio se copian en la carpeta de imágenes como `servicio-<id>.pdf`, `.jpg`, `.png`, `.mp4` o `.mov`. No aparecen entre los fondos.
- La base está en la carpeta de datos de la app de cada sistema, en `FCI Presenter/library.sqlite`.
- Los libros se identifican con códigos USFM (`JHN`, `1CO`).
- Identificadores UUID, para poder importar y exportar sin choques.
- Toda migración tiene un test que parte del esquema anterior con datos.

## Búsqueda

- El índice de palabras de la Biblia se crea en memoria al abrir la app, fuera del hilo de la interfaz.
- Las canciones también se buscan en un índice en memoria, `SongIndex`, que se actualiza al guardar, importar o borrar. Una frase se encuentra aunque abarque dos líneas. La tabla FTS5 `song_search` se sigue llenando, pero ya no se consulta (spec 052).
- Ignora mayúsculas, tildes y signos: `corazon` encuentra `corazón`.
- Acepta palabras incompletas mientras se escribe.
- Las canciones relacionadas se comparan en memoria, de 20 en 20 para no detener la proyección, y sin tablas propias. Una frase en común son cuatro palabras seguidas o más, y lo que pocas canciones comparten pesa más (spec 035).
- Orden de las canciones: la frase en el título, en el artista y en la letra; luego las palabras sueltas en el título o el artista, en una línea o dos seguidas, y en cualquier parte.
- Si ninguna canción coincide, se aceptan palabras parecidas, y la lista lo dice (spec 052).
- Cada búsqueda nueva cancela la anterior.

## Archivo de canciones

Es el que abre **Importar canciones** (spec 044). Texto JSON en UTF-8:

```json
{
  "format": "fci-songs",
  "version": 1,
  "songs": [
    {
      "id": "anterior-001",
      "title": "Título",
      "lyrics": "Primera línea\ncontinúa\n\nSegunda línea",
      "artists": ["Autor"],
      "genres": ["Himno"],
      "topics": ["Adoración"]
    }
  ]
}
```

- `id`, `title` y `lyrics` son obligatorios. El `id` es fijo: evita repetir la canción al importar otra vez.
- Una línea en blanco separa lo que se proyecta de una vez, igual que al escribir una canción.
- Una canción se considera repetida si coincide el `id`, o el título y la letra, sin contar tildes, mayúsculas ni signos. Lo que ya está no se cambia.
