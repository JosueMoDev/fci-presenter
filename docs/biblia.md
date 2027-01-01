# Biblia

La Biblia funciona sin internet. `LocalBibleProvider` implementa el puerto `BibleProvider` y lee los archivos JSON de `apps/presenter/assets/bibles/`. La interfaz no sabe de dónde viene un pasaje.

- Cada archivo se registra en `local_bibles.dart` con su nombre, editorial y derechos. Solo se ofrecen las que tienen su archivo presente.
- La Reina-Valera 1909 es de dominio público y viene en el repositorio.
- La app siempre empieza en Génesis 1, en la versión por defecto de los Ajustes. Mientras no se elija ninguna es la RVR1960. Si no está o no se puede leer, usa la siguiente que funcione.
- En pantalla, cada versículo lleva su cita y la versión corta: `Juan 3:16 · RVR1960`. Los derechos de la versión se muestran al final del capítulo, en el panel.
- Cambiar de versión actualiza el versículo en vivo solo si es del capítulo abierto.
- El texto bíblico nunca se altera, resume ni corrige.
- Si un archivo no se puede leer, la app lo indica y lo que está en vivo no cambia.
- Mi servicio guarda solo la referencia. Los versículos seguidos forman una sola: `RVR1960/GEN.1.1-5`.
- Un test revisa que cada archivo presente tenga 66 libros, 1189 capítulos y ningún versículo vacío.
