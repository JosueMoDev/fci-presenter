# 015 - Apariencia del panel

Estado: **aprobada el 2026-12-29, implementada, pendiente de probar en la app real**

## Problema

El panel del operador solo existe en oscuro. En una sala con luz cuesta leerlo, y no respeta la apariencia elegida en la computadora.

## Comportamiento

- En Ajustes hay una sección **Apariencia** con tres opciones: **Sistema**, **Claro** y **Oscuro**.
- **Sistema** es la opción por defecto. Sigue la apariencia de la computadora y cambia con ella, sin reiniciar la app.
- **Claro** y **Oscuro** se mantienen aunque cambie la computadora.
- Como los demás ajustes, se elige y se confirma con **Aplicar**. **Restablecer** vuelve a Sistema.
- Cambia todo lo que ve el operador: pestañas, lector de la Biblia, editores, avisos, la pantalla de la llama y la barra de la ventana.
- **Nunca cambia lo que se proyecta.** El fondo, la letra y sus colores siguen siendo los del tema de proyección, también en la vista previa.
- El claro usa un morado más oscuro, porque el actual casi no se lee sobre un fondo claro.

## Colores del claro

Tonos crema suaves, sin blanco puro en las superficies, para que no cansen la vista.

| Uso | Color | Contraste |
|---|---|---|
| Fondo | `#F3EFE9` | |
| Paneles | `#FDFBF8` | |
| Botones | `#ECE6DD` | |
| Selección | `#EAE2F7` | |
| Borde de los campos | `#8A8073` | 3,4 a 1 sobre el fondo |
| Texto | `#26221E` | 15,3 a 1 sobre los paneles |
| Texto secundario | `#615A51` | 5,5 a 1 en el peor caso |
| Acento | `#6B46C1` | 5,2 a 1 en el peor caso |

El oscuro es el actual y no cambia.

## Criterios

- CA-01: sin haber elegido nada, el panel usa la apariencia de la computadora y cambia con ella.
- CA-02: Claro y Oscuro se mantienen aunque cambie la computadora.
- CA-03: elegir una opción activa Aplicar, y nada cambia hasta aplicar.
- CA-04: la opción elegida vuelve al reabrir la app.
- CA-05: cambiar la apariencia no cambia lo que está en vivo, ni las salidas, ni la vista previa.
- CA-06: en claro y en oscuro, el texto, el texto secundario y el acento tienen un contraste mínimo de 4,5 a 1 sobre las superficies donde se usan.
- CA-07: ninguna pantalla del operador conserva colores del otro modo.
- CA-08: la barra de la ventana sigue la misma apariencia que el panel.
- CA-09: los ajustes guardados antes de esta spec se conservan.

## Límite

Termina cuando el operador puede usar el panel en claro, en oscuro o según el sistema, sin afectar la proyección.

## Fuera de alcance

- Elegir otros colores para el panel.
- Cambiar los temas o los fondos de proyección.
- Cambiar el icono de la app según el modo.

## Decisiones técnicas

- Los colores fijos pasan a depender de la apariencia. Hoy son 83 usos en 33 archivos; ninguno está en las salidas.
- La opción se guarda en `AppSettings`, sin migración de la base de datos.
- CA-08 se confirma a mano en la app real.
