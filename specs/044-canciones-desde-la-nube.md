# 044 - Traer canciones desde la nube

Estado: **etapa 1 terminada**. Aprobada e implementada el 2027-01-01, con los tests en verde. El equipo la dio por cerrada el 2027-01-01. Falta convertir las canciones de la app anterior. En la iMac con High Sierra se revisa en el ensayo de la spec 030. La etapa 2, Cloudinary, sigue sin aprobar.

## Problema

Pasar a mano todas las canciones de la app anterior es el trabajo más pesado para empezar a usar esta. Además, cada computadora tiene su propia biblioteca: lo que se escribe en una no llega a la otra.

## Evaluación

**Se puede hacer con Cloudinary.** Cloudinary guarda archivos y los entrega por internet; no es una base de datos. Por eso no se guarda cada canción por separado, sino un solo archivo con todas, que la app descarga y copia en su biblioteca.

| Tema | Resultado |
|---|---|
| Espacio | El plan gratis admite archivos de este tipo de hasta 10 MB. Unas 2000 canciones ocuparían cerca de 4 MB |
| Costo | El plan gratis da 25 créditos al mes. Un crédito cubre 1 GB guardado o 1 GB descargado. Sobra para letras |
| Clave | La app solo lee una dirección. La clave de Cloudinary nunca va dentro de la app |
| Privacidad | Quien tenga la dirección puede descargar el archivo. Las letras suelen tener derechos de autor: no se debe publicar esa dirección |
| Sin internet | Las canciones quedan guardadas en la biblioteca. Solo hace falta internet al actualizar |
| iMac | Hoy la versión para High Sierra bloquea toda conexión. Habría que permitir solo la de Cloudinary, y probar que un sistema tan viejo la acepta |

**Lo difícil no es Cloudinary, es sacar las canciones de la app anterior.** De eso depende todo lo demás, y todavía no se ha visto en qué formato las guarda.

### Alternativas

| Opción | A favor | En contra |
|---|---|---|
| **A. Importar un archivo** desde la computadora | Sin internet, sin cuentas y sin cambiar permisos. Resuelve la migración | Hay que llevar el archivo a cada computadora |
| **B. Descargar de Cloudinary** | Todas las computadoras se actualizan con un botón | Requiere cuenta, permisos nuevos y un ADR |
| **C. Sincronizar en los dos sentidos** | Lo escrito en una computadora llega a las demás | Necesita servidor, usuarios y resolver choques. Demasiado para este problema |

**Recomendación: A primero y B después.** Usan el mismo archivo y las mismas reglas para guardar, así que A es la mitad del trabajo de B y ya deja las canciones en la iMac. C no se recomienda.

## Comportamiento

### Etapa 1: importar un archivo

- En la pestaña Música, junto a Nueva canción, **Importar canciones** abre la ventana del sistema para elegir el archivo.
- Antes de guardar, la app dice cuántas son nuevas, cuántas ya están y cuántas no se pueden leer. Nada se guarda hasta confirmar.
- Una canción que ya está no se repite. Si alguien la cambió en esta computadora, se conserva la de aquí.
- Importar nunca borra canciones.
- Las que no se pueden leer se muestran en una lista, con el motivo.

### Etapa 2: descargar de Cloudinary

- En Ajustes se pega una vez la dirección del archivo.
- **Buscar canciones nuevas** lo descarga y sigue los mismos pasos de la etapa 1.
- Nunca se descarga solo: lo decide el operador, para no gastar internet durante el culto.
- Sin internet, o si la descarga falla, lo dice y todo queda como estaba.

## Criterios

- CA-01: importar guarda título, artistas, géneros, temas y letra, con sus tildes y sus líneas separadas.
- CA-02: antes de guardar se ve el resumen, y cancelar no cambia nada.
- CA-03: importar dos veces el mismo archivo no repite canciones.
- CA-04: una canción cambiada en esta computadora no se reemplaza.
- CA-05: importar nunca borra una canción.
- CA-06: una canción con errores no impide guardar las demás, y se dice cuál fue.
- CA-07: un archivo que no es de canciones se rechaza y se explica.
- CA-08: importar 2000 canciones no detiene la proyección.
- CA-09: las canciones importadas se buscan y se relacionan como las demás, sin internet.
- CA-10: la descarga solo empieza cuando el operador la pide.
- CA-11: sin internet, o con la descarga a medias, la biblioteca queda igual.
- CA-12: la app solo se conecta a la dirección de Cloudinary guardada en Ajustes.
- CA-13: funciona igual en la versión para High Sierra.

## Límite

Termina cuando las canciones de la app anterior están en la biblioteca y otra computadora puede traerlas con un botón.

## Fuera de alcance

- Imágenes: en Cloudinary van solo las canciones, por decisión del equipo.
- Subir canciones a Cloudinary desde la app.
- Sincronizar en los dos sentidos, usuarios y contraseñas.
- Actualizar en segundo plano.

## Decisiones técnicas

- El archivo es JSON, con un identificador fijo por canción. Ese identificador evita repetirlas.
- Convertir las canciones de la app anterior a ese archivo se hace una sola vez, con un script fuera de la app.
- La etapa 1 no agrega dependencias. La etapa 2 necesita un ADR, porque la app deja de ser completamente ajena a internet: permiso de red en macOS y una excepción al bloqueo de Electron.

## Por decidir

1. **La app anterior:** según el equipo se llama Proyecktor o algo parecido, y guarda las canciones en texto y en una base de datos local. No se encontró documentación pública con ese nombre. Hace falta el archivo, o una copia, con dos o tres canciones de ejemplo.
2. **La etapa 2:** si se aprueba la descarga de Cloudinary, con su ADR.
3. **Canciones corregidas:** si una canción cambia en la nube y nadie la tocó en esta computadora, ¿se actualiza? Propuesta: sí, y el resumen dice cuántas.
