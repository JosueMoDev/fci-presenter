# Biblia

La Biblia funciona sin internet. `LocalBibleProvider` implementa el puerto `BibleProvider` y lee los archivos JSON de `apps/presenter/assets/bibles/`. La interfaz no sabe de dónde viene un pasaje.

- Cada archivo se registra en `local_bibles.dart` con su nombre, editorial y derechos. Solo se ofrecen las que tienen su archivo presente.
- La Reina-Valera 1909 es de dominio público: viene en el repositorio y es la versión por defecto.

- La atribución de la versión acompaña siempre al texto.
- El texto bíblico nunca se altera, resume ni corrige.
- Si un archivo no se puede leer, la app lo indica y lo que está en vivo no cambia.
- Mi servicio guarda solo la referencia del versículo.
- Un test revisa que cada archivo presente tenga 66 libros, 1189 capítulos y ningún versículo vacío.
