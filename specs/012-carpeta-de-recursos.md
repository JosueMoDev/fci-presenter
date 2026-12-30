# 012 - Carpeta de recursos

Estado: **terminada, probada en la app real el 2026-12-29**

La primera versión solo leía una carpeta elegida. En esta la carpeta es de la app: ella la crea, guarda ahí sus imágenes y la mueve.

## Problema

Las imágenes para proyectar necesitan un lugar fijo y conocido, que la app administre y que se pueda cambiar de ubicación sin dejar copias sueltas.

## Comportamiento

### Ubicación

- Se elige una ubicación, y dentro de ella la app crea `fci/assets`. Si se elige `Documentos`, la carpeta es `Documentos/fci/assets`.
- Por defecto, la ubicación es la raíz del usuario: `/Users/<usuario>/fci/assets`.
- Durante el desarrollo es `/Users/<usuario>/dev/fci/assets`. Se cambia antes de entregar el MVP.
- Si se elige una carpeta que ya se llama `fci` o `fci/assets`, se usa esa y no se crea otra dentro.
- Elegir la ubicación en la ventana del sistema le da permiso a la app, que lo recuerda al reabrir.

### Cambiar la ubicación

1. En Ajustes, **Cambiar ubicación** y luego **Aplicar**.
2. Un aviso dice de dónde a dónde se mueven las imágenes y cuántos archivos son, y pide confirmar. Su diseño está en la spec 021.
3. Aparece la pantalla de la llama, que se llena según lo copiado. Bloquea el panel hasta terminar.
4. La app crea `fci/assets` en la nueva ubicación, copia todo y comprueba que cada copia sea idéntica.
5. Solo entonces guarda la ubicación nueva y borra la carpeta anterior.

Durante el cambio, las pantallas de proyección siguen mostrando lo que está en vivo.

### Cuidado al borrar

- Nunca se borra nada antes de comprobar todas las copias.
- Se borran solo los archivos copiados, y después `assets` y `fci` si quedaron vacías. La ubicación elegida por el usuario nunca se borra.
- Si algo falla a la mitad, se quitan las copias incompletas, la carpeta anterior queda entera y la app sigue usándola.
- Si la nueva ubicación ya tenía un `fci/assets`, sus archivos se conservan. Si dos se llaman igual y son distintos, quedan los dos, uno con otro nombre.
- Si la carpeta anterior no está disponible, por ejemplo en un disco desconectado, se avisa. Se puede seguir con una carpeta vacía, y la anterior no se toca.

### En Ajustes

- Se ve la ruta y se puede abrir en el Finder. El número de imágenes se quitó en la spec 021.
- **Restablecer** vuelve a la ubicación por defecto. También mueve las imágenes, al aplicar.
- Si la carpeta falta o perdió el permiso, la app abre igual, lo explica y permite elegir otra ubicación.

## Criterios

- CA-01: al abrir la app por primera vez existe la carpeta por defecto.
- CA-02: si la carpeta ya existe, sus archivos quedan igual.
- CA-03: elegir una ubicación activa Aplicar, y nada se crea ni se mueve hasta aplicar y confirmar.
- CA-04: cancelar la ventana del sistema o la confirmación no cambia nada.
- CA-05: al reabrir la app, la ubicación elegida sigue disponible sin pedir permiso otra vez.
- CA-06: Ajustes muestra la ruta.
- CA-07: si la carpeta no está disponible, la app abre, lo explica y permite elegir otra.
- CA-08: al mover, la carpeta nueva tiene todos los archivos, idénticos, y la anterior ya no existe.
- CA-09: si falla cualquier paso de la copia, la carpeta anterior queda igual y la app la sigue usando.
- CA-10: los archivos que ya estaban en la nueva ubicación no se pierden ni se reemplazan.
- CA-11: fuera de `fci` no se borra ni se cambia nada.
- CA-12: el cambio bloquea el panel con la llama y no cambia lo que está en vivo.
- CA-13: funciona igual con el ejecutable release.

## Límite

Termina cuando la app administra `fci/assets` y puede moverla de ubicación sin perder ni dejar archivos.

## Fuera de alcance

- Elegir y proyectar imágenes: es la spec 007.
- Subcarpetas creadas por el usuario dentro de `assets`: se conservan. Si hay alguna, la app lo avisa y no borra la carpeta anterior.
- Mover la base de datos o las Biblias a esta carpeta.

## Decisiones técnicas

- La app sigue aislada por macOS. El permiso para la ubicación elegida pasa de lectura a lectura y escritura.
- El permiso se recuerda con un marcador seguro de macOS (*security-scoped bookmark*).
- La carpeta por defecto se cambia en `native_location_access.dart` y en los dos archivos `.entitlements`, a la vez.

## Riesgo

- Los permisos dependen de la firma. CA-01, CA-05, CA-08 y CA-13 se confirman a mano en la app real.
- Mientras la app no esté firmada con una cuenta de Apple, es posible que al instalar una compilación nueva haya que elegir otra vez la ubicación cambiada.
- Si la app se cierra entre la copia y el borrado, no se pierde nada, pero puede quedar la carpeta anterior.
