# Biblia y YouVersion

Todas las fuentes implementan el puerto `BibleProvider`. La interfaz no sabe de cuál viene un pasaje.

| Proveedor | Uso |
|---|---|
| `YouVersionProvider` | Principal: catálogo, pasajes y búsqueda |
| `LocalBibleProvider` | Versiones guardadas en el dispositivo, incluidas las de dominio público |

- No hay SDK oficial para Flutter. Se consume la API REST con dio, solo dentro de `bible_providers/youversion/`.
- La búsqueda de YouVersion devuelve referencias, no texto. El texto se pide después, solo para lo que se va a mostrar.
- Los permisos son por versión: `canProject`, `canStoreOffline`. Mientras no se confirmen en su licencia, valen `false`.
- Una versión sin `canProject` no se ofrece para proyectar, y una sin `canStoreOffline` no se guarda.
- Se respeta `Cache-Control` y el límite de peticiones. Los reintentos esperan cada vez más.
- La atribución de la versión acompaña siempre al texto.
- El texto bíblico nunca se altera, resume ni corrige.
- Sin conexión, la app lo indica y ofrece las versiones guardadas. Nunca bloquea la interfaz.
- La App Key no se escribe en el código ni se sube al repositorio. Se obtiene mediante el puerto `SecretStore`.
