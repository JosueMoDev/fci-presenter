# 003 - Motor de proyección y panel del operador

Estado: **borrador, pendiente de aprobación**

## Problema

Los demás módulos necesitan un lugar común donde entregar su contenido y proyectarlo. Sin el motor no se puede construir el cancionero, los anuncios ni la Biblia.

El operador debe ver todo el contenido, elegir un fragmento con un clic o con el teclado, y saber en todo momento qué está viendo la congregación.

## Comportamiento

### Motor (`core`)

- Función pura `(estado, comando) → estado`, con los comandos `Project`, `Next`, `Previous` y `SetMode` de `docs/proyeccion.md`.
- El estado guarda una copia del contenido que está en vivo. Editar o borrar la canción original no cambia lo proyectado.
- Un comando que no se puede cumplir deja el estado igual.
- Poner en vivo un fragmento siempre lo muestra: si la pantalla estaba en negro o sin texto, vuelve a normal.

### Panel (`presenter`)

- Centro: el contenido abierto, como lista numerada. El fragmento en vivo se distingue.
- Arriba: una vista previa por cada pantalla de salida, con su nombre y su proporción real, y el título del contenido en vivo. Todas muestran lo mismo, dibujado con el mismo widget que usarán las salidas.
- Sin pantallas de salida, una sola vista previa en 16:9.
- Abajo: Anterior, Siguiente, Sin texto y Negro. Sin texto es el control principal para limpiar la pantalla; Negro queda como botón secundario, sin tecla.
- Mientras no exista el cancionero, la app abre con dos contenidos de ejemplo. Se quitan en la spec 004.
- Mientras no haya salidas reales, las pantallas de las vistas previas también son de ejemplo.

### Teclado

| Tecla | Acción | Sobre qué contenido |
|---|---|---|
| `↓` o `→` | Siguiente | El que está en vivo |
| `↑` o `←` | Anterior | El que está en vivo |
| Números | Proyecta la línea con ese número | El que está abierto en el panel |
| `Enter` | Confirma el número pendiente | El que está abierto en el panel |
| `Esc` | Cancela el número pendiente | - |
| `T` | Limpia el texto y deja el fondo; al repetirla, el texto vuelve | - |

Números de línea:

- Si el número escrito no puede ser el inicio de otro mayor, se proyecta al instante. Si puede serlo, queda pendiente, se ve en el panel y espera `Enter` u otro dígito.
- Ejemplo con 12 líneas: `5` se proyecta al instante; `1` espera; `1` y `2` proyectan la 12.
- Un dígito que forme un número inexistente se ignora.
- El número pendiente se descarta sin proyectar nada a los 3 segundos, o al hacer clic, usar las flechas o abrir otro contenido.

## Criterios

### Motor

| Id | Criterio |
|---|---|
| CA-01 | `Project` pone en vivo el fragmento indicado y solo ese |
| CA-02 | `Project` con un fragmento que no pertenece al contenido deja el estado igual |
| CA-03 | `Next` y `Previous` pasan al fragmento vecino del contenido en vivo |
| CA-04 | `Next` en el último, `Previous` en el primero y ambos sin nada en vivo dejan el estado igual |
| CA-05 | `SetMode` cambia el modo y conserva el fragmento en vivo |
| CA-06 | `Project`, `Next` y `Previous` devuelven el modo a normal cuando ponen en vivo un fragmento |
| CA-07 | El estado se convierte a datos serializables y se recupera idéntico |

### Panel

| Id | Criterio |
|---|---|
| CA-08 | El panel muestra todos los fragmentos del contenido abierto, numerados desde 1 |
| CA-09 | Un clic en un fragmento lo pone en vivo y lo resalta; el anterior deja de estar resaltado |
| CA-10 | Abrir otro contenido no cambia lo que está en vivo |
| CA-11 | Con otro contenido abierto, las flechas siguen moviendo el que está en vivo |
| CA-12 | Un número que no puede ser el inicio de otro mayor proyecta su línea al instante |
| CA-13 | Un número que puede ser el inicio de otro queda pendiente y visible, y no proyecta hasta `Enter` u otro dígito |
| CA-14 | Un número inexistente no proyecta nada |
| CA-15 | El número pendiente se descarta con `Esc`, a los 3 segundos, con un clic, con las flechas o al abrir otro contenido |
| CA-16 | Mientras se escribe en un campo de texto, ninguna de estas teclas cambia lo que está en vivo |
| CA-17 | `T` y el botón Sin texto limpian el texto, y al repetirlos vuelve. El botón Negro hace lo mismo con el negro |

### Vista previa

| Id | Criterio |
|---|---|
| CA-18 | En normal muestra fondo y texto; sin texto, solo el fondo; en negro, todo negro |
| CA-19 | El texto se dibuja lo más grande posible, sin cortarse y con un margen del 5 %, en 1024×768, 1280×720, 1920×1080, 2560×1080 y 3840×2160 |
| CA-20 | La cita y la atribución se muestran cuando el fragmento las tiene |
| CA-21 | Cambiar de fragmento no redibuja el fondo |
| CA-22 | Hay una vista previa por pantalla de salida, con su nombre y su proporción, y todas muestran el mismo fragmento y modo |
| CA-23 | Sin pantallas de salida se muestra una sola vista previa en 16:9 |

## Fuera de alcance

- Ventanas de salida reales: esperan el ADR de la spec 001.
- Guardar y recuperar la sesión: necesita la base de datos, que llega con la spec 004.
- Temas: `ProjectionState` recibe el tema en la spec 005. Hasta entonces hay un solo degradado fijo.
- Otros orígenes de comandos: cada comando lleva su origen, pero por ahora solo existe `operator`.
- Diseño para tablet y teléfono.
