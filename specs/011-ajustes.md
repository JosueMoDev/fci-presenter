# 011 - Ajustes

Estado: **propuesta, pendiente de aprobación**

Incluye los temas de proyección, que tenían reservado el número 009. Ese número queda sin usar.

## Problema

- La Biblia siempre empieza en la RVR1960, y no se puede elegir otra.
- Todo se proyecta con la misma letra, color y alineación. Una letra que se lee bien en una pantalla puede leerse mal en un proyector.

## Comportamiento

### Dónde está

- Un botón con un engranaje, a la derecha de las pestañas, abre los ajustes en el panel derecho. La vista previa sigue a la izquierda.
- Tiene dos secciones: **Biblia** y **Proyección**.
- Abrirlo o cerrarlo no cambia lo que está en vivo ni lo que cada pestaña tenía abierto.

### Biblia

- Se elige la versión por defecto entre las que tiene la app.
- Se guarda al elegirla y vale desde la próxima vez que se abra la app. No cambia el capítulo abierto ni lo proyectado.
- Mientras no se elija ninguna, es la RVR1960.
- Si la elegida falta o está dañada, se abre la siguiente que funcione, como en la spec 010. La elección no se borra.
- Las versiones usadas antes de esta spec no cuentan como elección.

### Proyección

Un solo tema para todo lo que se proyecta: canciones, versículos y anuncios.

| Opción | Valores | Al inicio |
|---|---|---|
| Letra | Sencilla o con serifa | Sencilla, la actual |
| Tamaño máximo | Normal, mediano o pequeño | Normal, el actual |
| Color del texto | Blanco, crema o amarillo | Blanco |
| Alineación | Izquierda o centro | Centro |
| Sombra del texto | Sí o no | No |

- Un ejemplo, dentro de los ajustes, muestra cada cambio al momento con el fondo elegido. Usa un versículo largo con su cita.
- Las salidas y la vista previa no cambian hasta pulsar **Aplicar**. Así se puede probar durante el culto sin que la congregación lo vea.
- Al aplicar, lo que está en vivo toma el tema nuevo sin quedar vacío. Pantalla negra y solo fondo siguen como estaban.
- **Restablecer** devuelve el ejemplo a los valores del inicio. También necesita Aplicar.
- Salir sin aplicar descarta los cambios del ejemplo.
- El texto sigue ocupando el mayor tamaño que quepa, sin cortarse, hasta el máximo elegido.
- El fondo se sigue eligiendo donde está hoy, debajo de la vista previa, porque se cambia durante el culto.

### Guardado

- Todo se guarda en la base de datos de la app y vuelve al abrirla.
- Finalizar o recuperar un servicio no cambia los ajustes.
- Si los ajustes guardados no se pueden leer, la app abre con los del inicio.
- Si no se pueden guardar, la app lo avisa.

## Criterios

- CA-01: el engranaje abre los ajustes, y al volver a una pestaña esta conserva lo que tenía abierto.
- CA-02: abrir, cambiar y cerrar los ajustes sin aplicar no cambia lo que está en vivo.
- CA-03: al reabrir la app, la Biblia empieza en Génesis 1 en la versión elegida.
- CA-04: sin elección, o viniendo de una versión anterior de la app, empieza en la RVR1960.
- CA-05: elegir la versión por defecto no cambia el capítulo abierto ni lo proyectado.
- CA-06: si la versión elegida falta o está dañada, se abre otra y la elección se conserva.
- CA-07: el ejemplo muestra cada opción antes de aplicarla.
- CA-08: al aplicar, las salidas y la vista previa muestran el mismo tema, sin quedar vacías y con el mismo modo.
- CA-09: con cualquier combinación de opciones, el texto y la cita caben en la pantalla sin cortarse.
- CA-10: con los valores del inicio, la proyección se ve igual que hoy.
- CA-11: los ajustes vuelven al reabrir la app, y finalizar un servicio no los toca.
- CA-12: unos ajustes dañados no impiden abrir la app.
- CA-13: mientras se ven los ajustes, los números del teclado no proyectan nada. Las flechas y `T` siguen funcionando.

## Límite

Termina cuando el operador puede elegir la versión por defecto y un tema para toda la proyección, y ambos vuelven al reabrir la app.

## Fuera de alcance

- Temas distintos por canción, por módulo o por elemento, y varios temas con nombre.
- Imágenes propias como fondo (007).
- Instalar o elegir otras letras de la computadora.
- Cambiar los colores del panel del operador.
- Importar versiones de la Biblia desde la app.

## Decisiones técnicas

- Los ajustes van en un registro propio, separado de la sesión, en la tabla de datos que ya existe. No hace falta una migración.
- Hoy la base puede tener guardada la última versión usada. Ese dato no se toma como versión por defecto: se ignora y su código se reemplaza.
- El tema llega a las salidas igual que el fondo. El motor de proyección no cambia.
- Sin dependencias nuevas.

## Riesgo

Las letras son las del sistema. En macOS se ven igual en Intel y en Apple Silicon. En Windows y Linux pueden variar, y habrá que decidir entonces si se incluyen dentro de la app.

## Por decidir

1. **Aplicar:** se propone un botón para no cambiar la pantalla por accidente. La alternativa es que cada opción cambie la proyección al momento.
2. **Opciones del tema:** si la tabla cubre lo que necesita la iglesia, o falta o sobra alguna.
3. **Versión por defecto:** se propone que valga desde la próxima vez que se abra la app. La alternativa es que el capítulo abierto también cambie al elegirla.
