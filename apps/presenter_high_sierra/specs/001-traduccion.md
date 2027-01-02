# 001 - Traducir la app a AppKit

Estado: **enfoque aprobado por el equipo el 2027-01-01**. Sin empezar.

## Problema

La app de Flutter ya está diseñada, especificada y probada, pero no abre en la iMac con High Sierra, y la versión con Electron va lenta. Hace falta la misma app, nativa.

## Comportamiento

Es una traducción, no una reinterpretación. La app hace lo mismo, se ve igual y usa los mismos textos, teclas y datos que la de Flutter. No se rediseña ni se vuelve a decidir nada que ya esté resuelto.

Solo cambia lo que High Sierra o AppKit obligan:

- Los iconos y la letra son los del sistema, donde existan (`docs/interfaz.md`).
- Los controles son los de AppKit, con el diseño de la app.
- La biblioteca es propia. La primera vez se copia la de Electron (`docs/datos.md`).
- No se traduce lo que existe solo por Flutter o por Electron.

Cualquier otra diferencia se pregunta antes, y se anota en `docs/paridad.md`.

## Orden

1. **Escribir toda la app**, en este orden: `Core`, `Infrastructure`, `Display`, `DesignSystem`, salidas, panel y cada función. Cada módulo se compila para 10.13 al terminarlo, para no acumular errores.
2. **Escribir los tests**, al final: unitarios, de integración y de estrés.
3. **Corregir** hasta que todos pasen.
4. **Crear la app** y probarla de verdad, en la iMac.

`docs/paridad.md` dice qué parte va quedando traducida.

## Criterios

- CA-01: cada función de `docs/paridad.md` está traducida, o dice por qué no aplica.
- CA-02: todo compila para `x86_64` con macOS 10.13, sin advertencias, salvo las aceptadas en `docs/macos-10-13.md`.
- CA-03: los tests de `packages/core` e `infrastructure` tienen su equivalente en Swift, con las mismas entradas y los mismos resultados.
- CA-04: los tests de `apps/presenter` y `packages/display` que comprueban un comportamiento tienen su equivalente. Los que solo comprueban algo de Flutter se listan como no aplicables.
- CA-05: un test de integración recorre la app como `AppTour`: las pestañas, los seis pasos, fondos, animaciones y temporizador.
- CA-06: una biblioteca con el esquema 11 se copia completa, y la original no cambia.
- CA-07: pasan las pruebas de estrés de `docs/arquitectura.md`.
- CA-08: un solo comando crea la app lista para copiar a la iMac.
- CA-09: en la iMac abre sin instalar nada más, y se cumplen las metas de `docs/proyeccion.md`.
- CA-10: en la iMac se opera un ensayo de una hora, sin cierres y con la memoria estable.

## Límite

Termina cuando el equipo opera un ensayo completo en la iMac.

## Fuera de alcance

- Funciones nuevas, rediseños y mejoras.
- Cambios en la app de Flutter o en la de Electron.
- Notarización y actualizaciones automáticas.
