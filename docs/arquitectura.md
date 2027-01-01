# Arquitectura

La regla de dependencias entre paquetes está en `AGENTS.md`.

## Estilo

Monolito modular con arquitectura hexagonal, dentro de una sola app. No hay servidor: el **front** y el **back** son capas del mismo programa, separadas por contratos.

```
FRONT   apps/presenter
        Pantallas, widgets, temas y notifiers
                       |
                       |  llama casos de uso, observa estado
                       v
BACK    packages/core
        Dominio, casos de uso y puertos
                       ^
                       |  implementa los puertos
          +------------+-------------+
          |                          |
packages/infrastructure       packages/display
SQLite, Biblias locales,      Ventanas y pantallas
archivos                      del sistema
```

## Estructura

```
apps/presenter/lib/
  bootstrap/               Arranque y conexión de puertos con implementaciones
  design_system/           Tokens, tipografía y componentes base
  features/
    projection/
    songs/
    announcements/
    bible/
    service_plan/
    important_dates/
    files/                 Archivos del servicio: agregarlos, miniaturas y grupos
    video/                 El video en vivo, sus controles y la ventana para convertir
    startup/               Carga inicial y pantalla de la llama
    workspace/             Pestañas y contenido abierto en cada una
    assets/                Carpeta de imágenes y modal para elegirlas
    settings/              Versión por defecto y tema de proyección
    themes/                Fondo de proyección
      <feature>_screen.dart
      <feature>_notifier.dart
      widgets/
  output/                  Lo que se dibuja en las pantallas de salida
apps/presenter/electron/   Ventanas, archivos y SQLite de la versión para High Sierra

packages/core/lib/src/
  projection/
  songs/
  announcements/
  bible/
  service_plan/
  files/
  important_dates/
  assets/
  settings/
    domain/                Entidades, valores y reglas
    application/           Casos de uso
    ports/                 Interfaces
  shared/                  Result, errores, identificadores

packages/infrastructure/lib/src/
  database/                Tablas, DAOs, migraciones, índices FTS5
  repositories/            Implementaciones de los puertos de datos
  bible_providers/
    local/
  media/                   Importación y ajuste de imágenes

packages/display/lib/src/

specs/                     Qué se construye, por feature
docs/adr/                  Decisiones técnicas y sus razones
```

## Front

Flujo en una sola dirección:

`Widget → Notifier → Caso de uso → Puerto`, y el estado regresa como un objeto inmutable.

- Un widget dibuja y emite intenciones. No contiene reglas de negocio.
- Un notifier coordina la pantalla. No conoce SQL, archivos ni ventanas.
- El estado de una pantalla es un tipo sellado: cargando, listo, vacío o error.
- Colores, espacios y tipografías salen de `design_system`, nunca escritos a mano.
- Los tamaños se deciden por el espacio disponible, no por el tipo de dispositivo.

## Back

- Un caso de uso representa una acción del usuario: `SearchSongs`, `OpenBibleChapter`, `DownloadBibleVersion`.
- Las entidades validan sus propias reglas. No existe una canción sin título ni una referencia bíblica imposible.
- Los errores esperados se devuelven como `Result<T, Failure>`. Las excepciones quedan para errores de programación.
- Un módulo no importa a otro. Si comparten algo, pasa por `shared` o por el contrato de proyección.

## Puertos

Son los contratos entre el back y el exterior. `core` los define y nadie más los modifica.

| Puerto | Responsabilidad | Implementación |
|---|---|---|
| `SongRepository` | Guardar y buscar canciones | Drift |
| `AnnouncementRepository` | Guardar y listar anuncios | Drift |
| `ServicePlanRepository` | Guardar y listar órdenes de culto | Drift |
| `ImportantDateRepository` | Guardar fechas y obtener las próximas | Drift |
| `SettingsStore` | Guardar los ajustes: versión por defecto, tema y carpeta | Drift |
| `LocationAccess` | Elegir una ubicación y recordar su permiso | Código nativo, en `display` |
| `AssetStore` | Guardar, borrar y mover las imágenes para proyectar | Archivos, en `infrastructure` |
| `PdfReader` | Abrir un PDF y dibujar sus páginas | `pdfrx`, en `bootstrap` |
| `VideoConverter` | Convertir un video que no se puede abrir | `avconvert`, solo en Electron |
| `BibleProvider` | Versiones, libros, capítulos y búsqueda | Archivos JSON locales |
| `MediaStore` | Importar imágenes y entregar su copia ajustada | Sistema de archivos |
| `SessionStore` | Guardar y recuperar lo que estaba en vivo | Drift |
| `DisplayGateway` | Listar pantallas, abrir y cerrar salidas, avisar cambios | Plugin de ventanas |

`bootstrap/` es el único lugar donde se elige qué implementación usa cada puerto. Los tests los sustituyen ahí mismo.

## Recorrido de una acción

El operador hace clic en una línea de una canción abierta:

1. El widget de la línea avisa a `ProjectionNotifier` con el identificador del fragmento.
2. El notifier ejecuta el caso de uso `ProjectFragment`.
3. El caso de uso envía el comando `Project` al motor, que devuelve un `ProjectionState` nuevo.
4. El notifier publica ese estado.
5. Cada salida lo recibe y dibuja la línea según su pantalla. El panel resalta la línea en vivo.
6. `SessionStore` guarda el estado en segundo plano. Si falla, lo que está en pantalla no cambia.

Toda acción nueva sigue este mismo recorrido.

## Tests por capa

| Capa | Tipo | Qué se comprueba |
|---|---|---|
| `core` | Unitarios | Reglas, casos de uso y motor de proyección |
| `infrastructure` | Integración con SQLite en memoria y archivos de Biblia | Consultas, migraciones, proveedores |
| `presenter` | Widgets y capturas de referencia | Estados, teclado y tamaños de pantalla |
| App completa | `integration_test` | Buscar, abrir y proyectar un fragmento |

`tool/check.sh` ejecuta formato, análisis, tests y cobertura de los cuatro paquetes. Se usa antes de cada commit.

`tool/check_outputs.sh` abre la app y comprueba las salidas en las pantallas externas conectadas. Desconectar el cable y revisar cómo se ve se hace a mano.

`tool/make_buzzer.cjs` genera el sonido de la chicharra, `apps/presenter/assets/sounds/buzzer.wav`.

`tool/build_high_sierra.sh` prueba la parte de Electron y crea el instalador para macOS 10.13 (ADR 0002). `tool/check_high_sierra.sh` abre esa versión, con datos temporales, y comprueba la base y una salida.

`tool/add_sample_songs.sh` guarda nueve canciones de prueba en la biblioteca, con letras inventadas, y abre la app. Las que ya están no se repiten ni se cambian.

`tool/check_service.sh` recorre Mi servicio en esas pantallas: bienvenida, rango, desbloqueo y las once animaciones, con la fluidez y la memoria medidas. Usa datos en memoria: no toca la biblioteca guardada.

`tool/check_app.sh` abre la app y la recorre sola, despacio, con clics reales: las cuatro pestañas, los seis pasos, fondos, animaciones y temporizador. Repite tres ciclos, o los que se pidan (`tool/check_app.sh 5`), y revisa errores y memoria. Usa datos en memoria. El mismo recorrido, `AppTour`, corre en los tests.

Las salidas se prueban como mínimo en 1024×768, 1280×720, 1920×1080, 2560×1080 y 3840×2160.
