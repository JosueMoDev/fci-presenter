# 033 - Proyectar imágenes y PDF

Estado: **terminada**. Aprobada el 2026-12-31 y probada por el equipo en Mac el 2026-12-31. En la iMac con High Sierra (CA-11), y con un PDF pesado (CA-08), se revisa en el ensayo de la spec 030.

Primera parte de «proyectar archivos». La segunda es el video, en la spec 034.

## Problema

Cuando alguien trae una presentación o unas fotos, el operador sale de la app, abre otro programa y acomoda su ventana en la pantalla de la iglesia, a la vista de todos.

## Comportamiento

### Agregar archivos

- Mi servicio tiene un sexto paso, **Archivos**, después de Anuncios.
- Ahí se arrastran los archivos desde Finder. Se pueden soltar en cualquier parte de la ventana mientras el paso está a la vista. También hay un botón **Agregar archivo**, para hacerlo con el teclado.
- Cada archivo queda como una tarjeta con su miniatura, el ícono de su tipo, su nombre y cuántas páginas o imágenes tiene.
- Soltar un archivo nunca lo proyecta.
- La app reconoce el tipo: un PDF se abre como páginas y una imagen como una sola. Varias imágenes soltadas juntas forman un grupo, en el orden de su nombre.
- La app guarda una copia en la carpeta de recursos. Sigue funcionando aunque se saque la USB o se borre el original.
- Un archivo dañado, con contraseña o de otro tipo no se agrega, y la app dice por qué.

### Proyectar

- **Reproducir**, en la tarjeta, pone en vivo la primera página o imagen y abre el archivo en el panel. Un clic en la tarjeta solo lo abre.
- El panel muestra miniaturas numeradas de las páginas o imágenes. Un clic proyecta esa, a pantalla completa.
- Las teclas son las de siempre: las flechas pasan a la siguiente o a la anterior, y un número y Enter van a esa página.
- La página se ve completa, sin recortes ni deformarse, sobre negro. No lleva texto ni degradado encima.
- Se puede cambiar el orden de las imágenes de un grupo, o quitar una.
- «Limpiar», «Proyectar en…» y las pantallas funcionan igual que con una canción.

## Criterios

- CA-01: al arrastrar un PDF, una imagen o varias, se abren como corresponde, sin cambiar lo que está en vivo.
- CA-02: el archivo queda en el paso Archivos y sigue ahí al reabrir la app.
- CA-03: funciona aunque el archivo original ya no exista.
- CA-04: un clic, las flechas y los números proyectan la página o imagen indicada.
- CA-05: se ve completa, nítida y sin deformarse en cualquier pantalla.
- CA-06: al pasar de página no hay parpadeo ni pantalla vacía. Si la siguiente no está lista, se queda la actual.
- CA-07: un archivo que no se puede abrir no cambia lo que está en vivo, y la app dice por qué.
- CA-08: con un PDF de 200 páginas, la memoria se estabiliza y el panel responde.
- CA-09: «Limpiar», «Proyectar en…» y la recuperación de la sesión funcionan con archivos.
- CA-10: todo se puede hacer sin ratón.
- CA-11: lo mismo se cumple en la versión para High Sierra, sin internet.

## Límite

Termina cuando un PDF o unas fotos se proyectan durante el culto sin salir de la app.

## Fuera de alcance

- Video y audio: spec 034.
- PowerPoint y Keynote. Se exportan a PDF antes, y pierden sus animaciones.
- Acercar, dibujar o señalar sobre una página, y editar el PDF.
- Pasar las imágenes solas cada cierto tiempo: spec 036.

## Decisiones técnicas

- Cada página o imagen es un `Fragment`, así que el motor y sus teclas no cambian. Un fragmento puede llevar una imagen en vez de texto.
- `pdfrx` lee los PDF y `desktop_drop` recibe los archivos arrastrados (ADR 0003).
- Los archivos del servicio se guardan con la migración 6 de la base de datos.
