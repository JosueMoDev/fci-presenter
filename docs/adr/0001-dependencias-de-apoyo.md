# ADR 0001 - Dependencias de apoyo

Estado: **aprobado el 2026-12-29**

## Contexto

La tabla de tecnología de `AGENTS.md` aprueba freezed y drift, pero no los paquetes que necesitan para generar código. Tampoco incluye un paquete para los tests de `core` e `infrastructure`, que no usan Flutter.

Además, Flutter 3.50 marca como obsoleto `package:flutter/material.dart` e indica usar `material_ui`.

## Propuesta

| Paquete | Versión | Dónde | Para qué |
|---|---|---|---|
| freezed_annotation | 3.1.0 | `core` | Anotaciones de freezed. Es la versión que exige freezed 4.0.3 |
| build_runner | 2.17.2 | `core`, `infrastructure` (desarrollo) | Ejecuta los generadores de código |
| drift_dev | 2.35.3 | `infrastructure` (desarrollo) | Genera el código de drift |
| test | 1.34.0 | `core`, `infrastructure` (desarrollo) | Tests sin Flutter |
| material_ui | 1.14.0 | `presenter` | Componentes Material fuera del SDK |

Con ellos se agrega freezed 4.0.3, ya aprobado, como dependencia de desarrollo de `core`.

## Alternativas

- **Sin generación de código:** igualdad y consultas escritas a mano. Obliga a descartar freezed y las tablas de drift.
- **`flutter_test` en todos los paquetes:** evita `test`, pero mete Flutter en `core`, contra la regla de dependencias.
- **Seguir con `flutter/material.dart`:** funciona por ahora, pero el análisis daría advertencias y habría que migrar después.
- **Solo `flutter/widgets.dart`:** sin dependencia nueva, pero habría que construir campos de texto, menús y diálogos propios.

## Consecuencias

- `material_ui` trae `cupertino_ui` de forma transitiva. `multiview_desktop` 2.1.0 acepta esta versión.
- El código generado no se analiza.
- Cada paquete resuelve sus dependencias por separado y tiene su propio `pubspec.lock`. No se usa un workspace de pub: compartiría las dependencias entre paquetes y un import indebido compilaría. Además, `test` 1.34.0 y el `flutter_test` de Flutter 3.50.4 exigen versiones distintas de `test_api`.
