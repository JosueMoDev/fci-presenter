# 052 - Buscar canciones sin trabas

Estado: **terminada**. El equipo la dio por cerrada el 2027-01-01. Aprobada e implementada el 2027-01-01, con los tests relacionados en verde. CA-08 y CA-10 se prueban en la app instalada.

## Problema

Con unas 600 canciones, la búsqueda de Música se congela al escribir y parece que no encuentra los fragmentos.

## Qué se midió

El 2027-01-01, en la laptop con M1, con las 628 canciones de la iglesia. Los tiempos del panel son en modo de pruebas, más lento que la app instalada: sirven para comparar partes, no como tiempo real.

| Qué | Resultado |
|---|---|
| 250 fragmentos de cuatro palabras tomados de las letras | La base encontró los 250 |
| Lugar de la canción en la lista | Primera en 173; entre las cinco primeras en 233; la peor, en el puesto 76 |
| Un fragmento con un error, `snto es el señor` | Ningún resultado |
| Buscar en la base | De 1 a 25 ms |
| El panel al escribir cada letra | Una pausa de 45 a 201 ms |

En Mi servicio, el buscador de Alabanza sí encuentra las canciones, pero la lista desaparece con cada letra hasta que llega la respuesta, y si la búsqueda falla no dice nada. En una computadora lenta parece que no hay resultados.

La base no es lo lento. En cada letra, el panel prepara todas las canciones encontradas, con toda su letra, aunque solo se vean unas diez: `s` encuentra 602. Ese trabajo ocurre en el hilo de la interfaz. Falta medirlo en la iMac.

## Comportamiento

- Escribir nunca se traba. Los resultados aparecen mientras se escribe, y los anteriores quedan hasta que llegan los nuevos.
- Se busca en el título, el artista, el género, el tema y toda la letra, sin tildes, mayúsculas ni signos.
- Orden:
  1. El título contiene la frase: primero el título exacto, luego el que empieza así. Después, el artista.
  2. La letra contiene la frase seguida, aunque abarque dos líneas.
  3. Todas las palabras están en el título o el artista.
  4. Todas las palabras están juntas, en una misma línea o en dos seguidas.
  5. Todas las palabras están en la canción, en cualquier lugar.
- La última palabra puede estar incompleta.
- Si no hay ningún resultado, se aceptan palabras parecidas, con una letra de más, de menos o cambiada, o dos seguidas invertidas, en palabras de cuatro letras o más. La lista lo dice: «Parecidas».
- Cada resultado muestra la línea encontrada, con el botón para proyectarla.
- La búsqueda de canciones de Mi servicio, en Alabanza, funciona igual. Mientras busca dice «Buscando…», si falla lo dice, y si la canción ya se agregó dice «Ya está en este servicio.»

## Criterios

- CA-01: con las canciones reales, cualquier fragmento de cuatro palabras seguidas pone su canción entre las que contienen esa frase, antes que las demás.
- CA-02: `snto es el señor` encuentra «Santo es el Señor».
- CA-03: se muestra la línea encontrada y se puede proyectar.
- CA-04: con 2000 canciones, buscar y ordenar tarda menos de 50 ms en la laptop.
- CA-05: el trabajo del panel por cada letra no crece con la cantidad de resultados: solo se preparan las filas visibles.
- CA-06: escribir rápido no muestra resultados de una búsqueda anterior sobre los de una nueva.
- CA-07: guardar, importar o borrar una canción se refleja en la búsqueda sin reiniciar.
- CA-08: buscar no detiene una animación ni un video en vivo.
- CA-09: las flechas, Enter y las marcas de la lista siguen igual.
- CA-10: en la iMac, de la tecla al resultado pasan menos de 100 ms, medido con el instalador.
- CA-11: en Alabanza, los resultados no desaparecen al escribir, y siempre se dice por qué no hay ninguno.

## Resultado

Medido el 2027-01-01 en la misma laptop, con las 628 canciones:

| Qué | Antes | Ahora |
|---|---|---|
| `snto es el señor` | Ningún resultado | «Santo es el Señor», de primera |
| 627 fragmentos de cuatro palabras, uno por canción | Sin medir | Ninguna canción sin la frase sale antes |
| Buscar | De 1 a 25 ms | De 1 a 6 ms |
| Filas preparadas con cada letra | Todas las encontradas, hasta 602 | Las visibles, unas 9 |

## Límite

Termina cuando escribir en Música se siente igual que en la Biblia, con la biblioteca real.

## Fuera de alcance

- Buscar por sonido o por significado.
- Cambiar cómo se ve la lista.

## Decisiones técnicas

- Un índice en memoria, como el de la Biblia, en `core`. Se arma al abrir y se actualiza con cada cambio.
- La base sigue guardando las canciones. No hay migración: la tabla FTS5 se sigue llenando, pero la búsqueda ya no la usa. Quitarla es una decisión aparte.
- Las letras reales no entran al repositorio. Los tests usan canciones inventadas, y la medición con las reales se hace aparte.
