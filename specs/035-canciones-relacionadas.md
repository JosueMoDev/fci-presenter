# 035 - Canciones relacionadas

Estado: **terminada**. Aprobada el 2026-12-31 y probada por el equipo en la app. El equipo pidió sumar las coincidencias en la letra.

## Problema

A veces alguien pide otra canción parecida, o el equipo alarga la alabanza sin aviso. El operador tiene que recordar un título y buscarlo mientras se sigue cantando.

`docs/producto.md` ya pide sugerir canciones por artista, género o temas en común. Esos datos se guardan desde la spec 004, pero hoy solo sirven para buscar.

## Comportamiento

- Al abrir una canción, debajo de su última línea aparece **Relacionadas**, con un máximo de cinco.
- Una canción está relacionada si comparte al menos un artista, un género, un tema o una frase de la letra. No importan las mayúsculas, los acentos ni los signos.
- Una frase es una coincidencia de cuatro palabras seguidas o más. Palabras sueltas no cuentan, porque casi todas las canciones comparten «Señor» o «amor».
- Primero salen las que tienen más en común. Lo que pocas canciones comparten pesa más: un tema que tienen 4 cuenta más que un género que tienen 200. Si empatan, van por título.
- Cada una muestra su título y lo que comparte. Por ejemplo: `Marcos Witt · Adoración`, o `Letra: «grande es tu fidelidad»`.
- Un clic en ella la abre en el panel, sin proyectarla. Un botón aparte la agrega a Mi servicio.
- Si ya está en Mi servicio, lo dice y no ofrece agregarla.
- Si no hay ninguna, la sección no aparece.
- Sale igual al abrir la canción desde Música o desde Mi servicio.
- `Tab` y `⇧` con flechas llegan a cada una y a su botón. Los números y las flechas solas siguen siendo para las líneas.

## Criterios

- CA-01: salen las que comparten artista, género, tema o una frase de la letra, y nunca la misma canción abierta.
- CA-02: `Adoración` y `adoracion` cuentan como lo mismo.
- CA-03: van ordenadas por cuánto comparten, donde lo menos común pesa más, y luego por título, con un máximo de cinco.
- CA-04: cada una dice qué comparte.
- CA-05: abrirla o agregarla no cambia lo que está en vivo.
- CA-06: una que ya está en Mi servicio lo indica y no se agrega dos veces.
- CA-07: sin nada en común, la sección no aparece.
- CA-08: al editar o borrar una canción, la lista se actualiza.
- CA-09: todo se puede hacer sin ratón, y las teclas de proyección funcionan igual.
- CA-10: con 2000 canciones, abrir una sigue siendo inmediato y la proyección no se detiene.
- CA-11: dos canciones sin artista, género ni temas se relacionan si comparten cuatro palabras seguidas de la letra, y no si solo comparten palabras sueltas.

## Límite

Termina cuando, desde una canción abierta, se puede abrir o agregar otra parecida sin buscarla.

## Fuera de alcance

- Sugerir por el significado de la letra, el tono, el ritmo o lo que se cantó antes.
- Completar solos los artistas, géneros y temas que falten.
- Relacionadas en la lista de Música o en el paso Alabanza.

## Decisiones técnicas

- La regla que decide cuáles se relacionan y en qué orden vive en `core`, sin Flutter, y se prueba sola.
- Sin tablas, migraciones ni dependencias nuevas.
- Las líneas de la canción aparecen de inmediato. La comparación se hace después, sin detener la interfaz, y la sección sale cuando está lista.
