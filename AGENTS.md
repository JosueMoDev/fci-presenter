# Church Presenter FCI

App local y multiplataforma para proyectar letras de canciones, anuncios y versículos en las pantallas de la iglesia Fraternidad Cristiana. La música se toca en vivo; la app proyecta la letra.

Se inspira en la forma de operar de Church Presenter: el contenido completo a la vista del operador y un clic para proyectar. Es un producto propio: no copia su código, su marca ni sus recursos gráficos.

Si una tarea contradice este documento, el agente se detiene y pregunta.

La versión nativa para High Sierra es otra app, en paralelo. Dentro de `apps/presenter_high_sierra/` manda el `AGENTS.md` de esa carpeta.

## Documentos

Leer el que corresponda antes de empezar la tarea. No hace falta leerlos todos.

| Documento | Leer antes de |
|---|---|
| `docs/producto.md` | Escribir una spec o decidir un comportamiento |
| `docs/arquitectura.md` | Crear o mover código, casos de uso, puertos o tests |
| `docs/proyeccion.md` | Tocar el motor, las salidas, los fondos o el rendimiento |
| `docs/datos.md` | Tocar tablas, migraciones o búsqueda |
| `docs/biblia.md` | Tocar la Biblia, sus versiones o sus archivos |
| `docs/interfaz.md` | Crear o cambiar pantallas |
| `docs/accesibilidad.md` | Agregar o cambiar teclas y comandos, o crear controles |

Cada regla vive en un solo documento. Si cambia una decisión, se actualiza ahí.

## Principios, en orden de prioridad

Cuando dos entren en conflicto, gana el de arriba.

1. **Lo que está en vivo no se interrumpe.** Ningún error, carga o búsqueda afecta lo que ve la congregación.
2. **Velocidad del operador.** Las acciones frecuentes se hacen con el teclado y responden al instante.
3. **Local primero.** Sin internet, la app abre, busca y proyecta todo lo que esté guardado.
4. **Simplicidad.** La solución más pequeña que cumpla la spec.
5. **Extensibilidad.** Un módulo nuevo se agrega sin modificar los existentes.

## Alcance

Proyección, cancionero, anuncios, Biblia, fondos, orden del culto, temporizador y cronómetro, y fechas importantes. Lo que no esté en `docs/producto.md` no se implementa sin una spec aprobada.

## Tecnología

Una sola base de código para todas las plataformas, en este orden:

| Etapa | Plataformas | Compromiso |
|---|---|---|
| MVP | macOS en Intel y en Apple Silicon | Funciona igual en ambas. Cada spec se prueba en Apple Silicon; antes de entregar el MVP se prueba todo en Intel, con el mismo ejecutable release copiado a esa Mac, sin instalar Flutter ni Xcode |
| High Sierra | macOS 10.13 en Intel | La misma app, compilada para web dentro de Electron (spec 030, ADR 0002) |
| Siguiente | Windows y Linux | El código no usa nada exclusivo de macOS fuera de `packages/display` |
| Después | Android e iOS | `core` e `infrastructure` se reutilizan; se adapta la interfaz |

El escritorio es el uso principal y define el diseño. No se sacrifica la experiencia de escritorio para anticipar la móvil.

| Área | Tecnología | Versión | Por qué |
|---|---|---|---|
| Framework | Flutter | 3.50.4 | Una sola interfaz para todas las plataformas |
| Lenguaje | Dart | 3.14 | Incluido en Flutter 3.50 |
| Componentes visuales | material_ui | 1.14.0 | Material fuera del SDK; el incluido en Flutter 3.50 está obsoleto |
| Estado e inyección | flutter_riverpod | 3.4.3 | Dependencias explícitas y fáciles de sustituir en tests |
| Base de datos | drift, sobre SQLite | 2.35.3 | Consultas tipadas, migraciones y trabajo fuera del hilo de la interfaz |
| Búsqueda de texto | SQLite FTS5 | incluida en SQLite | Búsqueda local, sin servicios externos |
| Modelos inmutables | freezed, con freezed_annotation 3.1.0 | 4.0.3 | Igualdad por valor y tipos sellados |
| Generación de código | build_runner | 2.17.2 | Ejecuta los generadores de freezed y drift |
| Generador de drift | drift_dev | 2.35.3 | Genera las consultas tipadas |
| Ventanas de salida | multiview_desktop | 2.1.0 | Todas las ventanas comparten un motor y un estado |
| Versión para High Sierra | Electron | 26.6.10 | Última serie que admite macOS 10.13 |
| SQLite para High Sierra | better-sqlite3 | 11.10.0 | Compilado para Electron 26 en Intel |
| Selección de archivos | file_selector | 1.1.0 | Cubre todas las plataformas |
| Lectura de PDF | pdfrx | 3.9.2 | Dibuja cada página con PDFium, sin internet (ADR 0003) |
| Archivos arrastrados | desktop_drop | 0.8.4 | Última versión compatible con file_selector 1.1.0 (ADR 0003) |
| Video | video_player | 2.14.1 | Reproduce con el sistema en Mac y con el navegador en Electron (ADR 0004) |
| Análisis estático | very_good_analysis | 11.0.0 | Reglas estrictas ya definidas |
| Tests sin Flutter | test | 1.34.0 | Para `core` e `infrastructure` |
| Dobles de prueba | mocktail | 1.0.5 | Sin generación de código |

Reglas de versiones:

- Flutter se fija con FVM. Las dependencias se fijan sin `^` y `pubspec.lock` se versiona.
- Subir una versión o agregar una dependencia requiere aprobación y un ADR.
- Flutter 3.50 requiere macOS 12 o superior.
- `multiview_desktop` está sujeto a la spec 001. Alternativa: `desktop_multi_window`.

## Regla de dependencias

Es una sola app, sin servidor. El front es `apps/presenter`; el back son los paquetes de `packages/`, en Dart.

| Paquete | Puede importar | No puede importar |
|---|---|---|
| `core` | Dart y freezed | Flutter, Drift, plugins |
| `infrastructure` | `core`, drift | `display`, `presenter` |
| `display` | `core`, Flutter, plugin de ventanas | `infrastructure`, `presenter` |
| `presenter` | `core`; los demás solo en `bootstrap/` | Drift o el plugin de ventanas, directamente |

Son paquetes separados para que una dependencia indebida no compile, en lugar de depender de la disciplina.

## Ciclo por feature

1. **Spec** en `specs/NNN-nombre.md`: problema, comportamiento, criterios numerados, límite y fuera de alcance. El límite dice dónde termina la feature.
2. **Aprobación** humana de la spec.
3. **Tests que fallan**, con el id del criterio en el nombre: `CA-03 ...`.
4. **Revisión** humana de los tests.
5. **Implementación** mínima, desde `core` hacia afuera.
6. **Verificación:** formato, análisis sin advertencias y en verde los tests relacionados con lo que toca la spec. Si alguno falla, se corrige y se corren todos. Antes de crear un instalador se corren todos, y solo se crea si pasan.
7. **Revisión** humana y autorización del commit.

## Límites del agente

- Propone; el equipo humano aprueba. Ninguna propuesta se da por aprobada sin una respuesta explícita.
- No hace commit, pull, push ni merge sin autorización explícita. Cada autorización vale solo para esa acción.
- No lee, crea ni modifica nada fuera de la carpeta del proyecto sin preguntar antes qué necesita y para qué.
- No modifica un test aprobado para que pase.
- No amplía el alcance de la spec ni cambia código no relacionado.
- Ante cualquier duda, consulta antes de implementar y presenta una propuesta. No supone.
- Una decisión que afecte la arquitectura se propone como ADR, con alternativas y consecuencias.

## Código

- El código legible tiene prioridad sobre el código corto o ingenioso.
- Se siguen las buenas prácticas de Dart y Flutter y la estructura de `docs/arquitectura.md`.
- Todo el código en inglés: nombres, archivos de código y tests. Toda la documentación y la interfaz en español.
- Nombres del dominio de forma consistente: `Song`, `SongLine`, `ServicePlan`, `ImportantDate`, `BibleChapter`, `Verse`, `ProjectableContent`, `Fragment`, `Output`.
- Sin comentarios en el código. Si algo necesita explicación, se mejora el nombre o se escribe un ADR.
- Sin `dynamic`, sin `!` y sin estado global mutable.
- Clases inmutables, funciones cortas y una responsabilidad por archivo.
- `const` siempre que sea posible.
