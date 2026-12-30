# 012 - Carpeta de recursos

Estado: **propuesta, pendiente de aprobación**

## Problema

La iglesia necesita un lugar conocido donde poner sus archivos para proyectar. Hoy la app no puede leer nada de la carpeta del usuario: macOS la mantiene aislada y no tiene ese permiso.

## Comportamiento

### Carpeta por defecto

- Es `fci/assets`, dentro de la carpeta del usuario: `/Users/<usuario>/fci/assets`.
- La app la crea al abrirse, si no existe. Si ya existe, la usa y no toca lo que tenga dentro.

### En Ajustes

- Una sección nueva, **Archivos para proyectar**, muestra la ruta de la carpeta, si está disponible y cuántas imágenes tiene.
- **Cambiar carpeta** abre la ventana del sistema para elegir otra. Elegirla ahí es darle permiso a la app, y solo a esa carpeta.
- La carpeta nueva también espera a **Aplicar**, como los demás ajustes. Cancelar la ventana no cambia nada.
- **Abrir carpeta** la muestra en el Finder, para poner archivos.
- **Restablecer** vuelve a `fci/assets`.
- El permiso se recuerda: no se vuelve a pedir al reabrir la app.

### Cuidado con los archivos

- La app solo lee. Nunca borra, mueve ni cambia archivos de esa carpeta.
- Cambiar de carpeta no mueve los archivos de la anterior.
- Cuentan las imágenes JPG y PNG que estén en la carpeta. Lo demás se ignora.

### Si algo falla

- Si la carpeta se borró, está en un disco desconectado o perdió el permiso, la app abre igual. Ajustes lo explica y ofrece elegirla de nuevo.
- Nada de esto cambia lo que está en vivo.

## Criterios

- CA-01: al abrir la app por primera vez existe `fci/assets` en la carpeta del usuario.
- CA-02: si la carpeta ya existe, sus archivos quedan igual.
- CA-03: elegir otra carpeta activa Aplicar, y no se guarda hasta aplicar.
- CA-04: cancelar la ventana del sistema no cambia nada.
- CA-05: al reabrir la app, la carpeta elegida sigue disponible sin pedir permiso otra vez.
- CA-06: Ajustes muestra la ruta y el número de imágenes, y se actualiza al volver a entrar.
- CA-07: si la carpeta no está disponible, la app abre, lo explica y permite elegir otra.
- CA-08: ninguna acción borra, mueve ni modifica archivos de la carpeta.
- CA-09: nada de lo anterior cambia lo que está en vivo ni retrasa el arranque.
- CA-10: funciona igual con el ejecutable release.

## Límite

Termina cuando la carpeta existe, se puede cambiar desde Ajustes y la app puede leer sus imágenes después de reabrirse.

## Fuera de alcance

- Proyectar esas imágenes como fondo. Es la spec 007, que usará esta carpeta.
- Videos, audio y subcarpetas.
- Copiar o importar archivos desde la app.
- Mover la base de datos o las Biblias a esta carpeta.

## Decisiones técnicas

- La app sigue aislada. Se agregan dos permisos: leer y escribir solo en `fci`, dentro de la carpeta del usuario, y leer la carpeta que el usuario elija.
- El permiso de la carpeta elegida se recuerda con un marcador seguro de macOS (*security-scoped bookmark*). Necesita un poco de código nativo. `file_selector`, que ya está instalado, abre la ventana pero no recuerda el permiso.
- La ruta y el marcador se guardan con los ajustes. No hace falta una migración ni una dependencia nueva.
- El acceso va detrás de un puerto de `core`. En Windows y Linux no hace falta el marcador.
- La alternativa es quitar el aislamiento. Sería más simple, pero la app tendría acceso a mucho más de la computadora y cambiaría la ubicación de la base de datos: habría que mover las canciones guardadas.

## Riesgo

El permiso para crear `fci` sin preguntar sirve fuera de la App Store, que es como se reparte la app hoy. Si algún día se publica allí, la primera vez habrá que pedir la carpeta con la ventana del sistema.

Los permisos dependen de la firma y no se pueden probar por completo con tests. CA-01, CA-05 y CA-10 se confirman a mano en la app real, antes de dar por terminado el resto.

## Por decidir

1. **Permiso:** se propone crear `fci/assets` sin preguntar y abrir la ventana solo al cambiar de carpeta. La alternativa es pedir permiso la primera vez.
2. **Alcance:** se propone dejar aquí solo la carpeta, y seguir con la 007 para usar las imágenes como fondo.
