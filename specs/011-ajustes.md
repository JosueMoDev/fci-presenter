# 011 - Ajustes

Estado: **terminada, probada en la app real el 2026-12-29**

Incluye los temas de proyección, que tenían reservado el número 009. Ese número queda sin usar.

## Problema

- La Biblia siempre empieza en la RVR1960, y no se puede elegir otra.
- Todo se proyecta con la misma letra, color y alineación. Una letra que se lee bien en una pantalla puede leerse mal en un proyector.
- La letra proyectada y los íconos del panel se ven muy gruesos.

## Comportamiento

### Dónde está

- Es una pestaña más, **Ajustes**, al final. La vista previa sigue a la izquierda.
- Tiene dos secciones: **Biblia** y **Tema de proyección**.
- Entrar o salir no cambia lo que está en vivo ni lo que cada pestaña tenía abierto.

### Biblia

- Se elige la versión por defecto entre las que tiene la app.
- Elegirla activa **Aplicar**. Al aplicar se guarda, y la pestaña Biblia pasa a esa versión en el mismo capítulo. Lo proyectado no cambia.
- Cambiar de versión con los botones de la pestaña Biblia no cambia la versión por defecto.
- Mientras no se elija ninguna, es la RVR1960.
- Si la elegida falta o está dañada, se abre la siguiente que funcione, como en la spec 010. La elección no se borra.
- Las versiones usadas antes de esta spec no cuentan como elección.

### Proyección

Un solo tema para todo lo que se proyecta: canciones, versículos y anuncios.

| Opción | Valores | Al inicio |
|---|---|---|
| Letra | Sencilla o con serifa | Sencilla, la actual |
| Grosor | Delgada o gruesa | Delgada; antes era más gruesa |
| Tamaño máximo | Grande, mediano o pequeño | Grande, el actual |
| Color del texto | Blanco, crema o lila; el lila reemplazó al amarillo en la spec 021 | Blanco |
| Alineación | Centro o justificado; el justificado reemplazó a la izquierda en la spec 021 | Centro |
| Sombra del texto | Sí o no | No |

- Un ejemplo, dentro de los ajustes, muestra cada cambio al momento con el fondo elegido. Usa un versículo largo con su cita.
- Las salidas y la vista previa no cambian hasta pulsar **Aplicar**. Así se puede probar durante el culto sin que la congregación lo vea.
- Al aplicar, lo que está en vivo toma el tema nuevo sin quedar vacío. Pantalla negra y solo fondo siguen como estaban.
- **Restablecer** devuelve la versión por defecto y el tema a los valores del inicio. También necesita Aplicar.
- Salir sin aplicar descarta todos los cambios.
- Aplicar solo está activo cuando hay algún cambio, de la versión o del tema.
- El texto sigue ocupando el mayor tamaño que quepa, sin cortarse, hasta el máximo elegido.
- El fondo se sigue eligiendo donde está hoy, debajo de la vista previa, porque se cambia durante el culto.

### Íconos y letra del panel

- Los íconos son propios, de línea fina, y los dibuja la app.
- Los botones y títulos del panel usan una letra menos gruesa.
- En ventanas angostas las pestañas muestran solo su nombre, para que quepan las seis.

### Guardado

- Todo se guarda en la base de datos de la app y vuelve al abrirla.
- Finalizar o recuperar un servicio no cambia los ajustes.
- Si los ajustes guardados no se pueden leer, la app abre con los del inicio.
- Si no se pueden guardar, la app lo avisa.

## Criterios

- CA-01: la pestaña abre los ajustes, y al volver a una pestaña esta conserva lo que tenía abierto.
- CA-02: abrir, cambiar y cerrar los ajustes sin aplicar no cambia lo que está en vivo.
- CA-03: al reabrir la app, la Biblia empieza en Génesis 1 en la versión elegida.
- CA-04: sin elección, o viniendo de una versión anterior de la app, empieza en la RVR1960.
- CA-05: elegir la versión por defecto activa Aplicar. Al aplicarla cambia la de la pestaña Biblia, conserva el capítulo y no cambia lo proyectado. Los botones de la pestaña Biblia no cambian la versión por defecto.
- CA-06: si la versión elegida falta o está dañada, se abre otra y la elección se conserva.
- CA-07: el ejemplo muestra cada opción antes de aplicarla.
- CA-08: al aplicar, las salidas y la vista previa muestran el mismo tema, sin quedar vacías y con el mismo modo.
- CA-09: con cualquier combinación de opciones, el texto y la cita caben en la pantalla sin cortarse.
- CA-10: Restablecer vuelve a los valores del inicio, que solo cambian el grosor de la letra respecto a la versión anterior de la app.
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
