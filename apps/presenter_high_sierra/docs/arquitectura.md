# Arquitectura

Las mismas capas que la app de Flutter: un solo programa, con el dominio en el centro y contratos hacia afuera. La regla de dependencias está en `AGENTS.md`.

```
App             Arranque, menú y conexión de puertos
  |
  +-- Presenter        Ventana del operador, controladores y dibujo de las salidas
  |       |
  |       v
  |     Core           Dominio, casos de uso y puertos
  |       ^
  |       +----------------------+
  |       |                      |
  +-- Infrastructure          Display
      SQLite, Biblias,        Pantallas y ventanas
      archivos, PDF           del sistema
```

## Estructura

```
apps/presenter_high_sierra/
  Sources/
    Core/
      Projection/  Songs/  Bible/  ServicePlan/  Announcements/
      Files/  Assets/  Clock/  Settings/  Themes/  Shared/
        Domain/  Application/  Ports/
    Infrastructure/
      Database/  Repositories/  Bible/  Files/
    Display/
    Presenter/
      DesignSystem/      Colores, medidas, letra, iconos y controles base
      Features/<función>/
      Output/            Lo que se dibuja en las pantallas de salida
    App/
  Tests/<módulo>Tests/
  Resources/
  tool/                  Compilar, probar y crear el instalador
  docs/  specs/
```

Las carpetas de `Sources`, `Tests` y `tool` se crean al traducir el primer archivo que las necesite. Las Biblias, la chicharra y el icono se toman de `apps/presenter/` al compilar; no se duplican en el repositorio.

## Recorrido de una acción

`Vista → Controlador → Caso de uso → Puerto`, y el estado regresa como un valor inmutable.

1. La vista avisa al controlador de la función, con un closure o un delegate.
2. El controlador ejecuta el caso de uso.
3. El caso de uso devuelve el estado nuevo.
4. El controlador lo publica en su `Store`.
5. Las vistas y las salidas que observan ese `Store` se actualizan.
6. Lo que se guarda va a una cola aparte. Si falla, lo que está en pantalla no cambia.

- **Vista:** dibuja y avisa. Sin reglas de negocio.
- **Controlador:** coordina una función. No conoce SQL, archivos ni ventanas. No es un `NSViewController` que lo hace todo: ese solo arma las vistas.
- **`Store<State>`:** guarda el estado actual y avisa a quien lo observa, siempre en el hilo principal. Observar devuelve un objeto que, al liberarse, deja de observar. Es el único mecanismo de estado; no se usan notificaciones, KVO ni bindings para eso. `NotificationCenter` queda para los avisos de macOS.
- El estado de una pantalla es un `enum`: cargando, listo, vacío o error.

## Equivalencias

| Flutter | Aquí |
|---|---|
| Clase `freezed` | `struct` con `let`, `Equatable` y `Codable` si se guarda |
| Clase sellada | `enum` con valores asociados |
| `Result<T, Failure>` | `Result<T, SomeFailure>` |
| `Future` | Closure al terminar, entregado en el hilo principal |
| `Stream` | `Store`, o una función para observar |
| Notifier y provider de Riverpod | Controlador con su `Store`, recibido por `init` |
| `Isolate` | Cola de GCD |
| Widget | `NSView` |
| `CustomPainter` | `CALayer` |

Lo que en Flutter existe por Flutter, como el foco propio o los archivos por plataforma, aquí se resuelve a la manera de AppKit.

## Puertos

Los de `docs/arquitectura.md` de la raíz, con los mismos nombres.

| Puerto | Implementación |
|---|---|
| `SongRepository`, `AnnouncementRepository`, `ServicePlanRepository`, `SettingsStore`, `SessionStore` | SQLite |
| `BibleProvider` | Archivos JSON dentro de la app |
| `AssetStore` | Sistema de archivos |
| `LocationAccess` | `NSOpenPanel`. Esta app no usa el sandbox de macOS: guarda la ruta, sin permisos especiales |
| `PdfReader` | PDFKit |
| `DisplayGateway` | `NSScreen` y `NSWindow`, en `Display` |
| `VideoConverter` | No se traduce al inicio: AVFoundation abre lo que abre el sistema, y el convertidor existe por Electron. Si en la iMac hace falta, se pregunta |

## Hilos

- El principal: interfaz, estado y motor de proyección.
- Una cola en serie para la base. Solo ella usa la conexión.
- Una cola para Biblias y búsqueda, y otra para imágenes y PDF.
- Una búsqueda nueva deja sin efecto la anterior: su resultado se descarta al llegar.

## Tests

| Módulo | Qué se comprueba |
|---|---|
| `Core` | Reglas, casos de uso y motor |
| `Infrastructure` | Consultas y copia de la biblioteca, con una base temporal; Biblias |
| `Presenter` | Controladores con puertos falsos, medidas del texto y teclas |
| App | Un recorrido completo, como `AppTour`, y las pruebas de estrés |

Se escriben al final de la traducción (`specs/001-traduccion.md`). Cada uno sale de un test de Dart, con las mismas entradas y resultados y el mismo nombre de criterio: `test_CA03_...`. Si Swift da otro resultado, se corrige Swift; si el de Dart parece un error, se pregunta.

Los puertos falsos se escriben a mano. No hay librería de mocks.

### Pruebas de estrés

Con datos inventados y temporales, nunca con la biblioteca de la iglesia:

| Prueba | Debe cumplir |
|---|---|
| Buscar en 5 000 canciones, letra por letra | Menos de 150 ms por búsqueda |
| Cambiar de línea 10 000 veces, con una animación encendida | Sin errores, y la memoria se estabiliza |
| Abrir y cerrar las salidas 200 veces | No quedan ventanas ni observadores vivos |
| Recorrer un PDF de 200 páginas de ida y vuelta | La memoria no pasa de las páginas que se conservan |
| Guardar y buscar a la vez, sin pausa | No se pierde nada ni se detiene el hilo principal |
| Cambiar de fondo, animación y video sin parar | La memoria se estabiliza |

Se hacen en un tiempo corto. La hora de uso continuo se prueba en la iMac.
