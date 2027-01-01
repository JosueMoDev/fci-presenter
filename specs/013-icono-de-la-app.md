# 013 - Icono de la app

Estado: **terminada, probada en la app real el 2026-12-29**

## Problema

La app se ve en el Dock y en el Finder con el icono de Flutter. No se reconoce como la app de la iglesia.

## Comportamiento

- El icono es la misma llama de la pantalla de carga, completa y en morado, sobre el fondo oscuro de la app.
- Tiene la forma de los iconos de macOS: un cuadrado de esquinas redondeadas con margen transparente.
- Se ve en el Dock, en el Finder y al cambiar de app.

## Criterios

- CA-01: ningún tamaño conserva el icono de Flutter.
- CA-02: están los siete tamaños que pide macOS, de 16 a 1024 píxeles, cada uno con su medida exacta.
- CA-03: la llama tiene los mismos trazos y el mismo color que la pantalla de carga.
- CA-04: las esquinas son transparentes y la llama queda centrada.
- CA-05: el ejecutable release muestra el icono nuevo en el Dock y en el Finder.

## Límite

Termina cuando la app en macOS muestra la llama como icono. Solo cambian las imágenes del icono.

## Fuera de alcance

- Iconos de Windows, Linux, Android e iOS. Se hacen con cada plataforma.
- Cambiar la pantalla de carga o el nombre de la app.

## Decisiones técnicas

- Las imágenes se generan a partir de los trazos que ya usa la pantalla de carga, sin agregar dependencias.
- CA-05 se confirma a mano en la app real.
