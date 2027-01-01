# Prueba: la app en High Sierra con Electron

Prototipo desechable. Responde una pregunta: ¿Flutter Web 3.50.4 dentro de Electron 26 proyecta con fluidez en la iMac Intel con macOS 10.13.6?

No comparte código con la app. Electron 26 es la última versión que admite macOS 10.13 y ya no recibe parches de seguridad; por eso la prueba bloquea todo acceso a internet.

## Generar el instalador

En la Mac de desarrollo, desde esta carpeta, con el Flutter 3.50.4 de FVM:

```
~/fvm/versions/3.50.4/bin/flutter build web --release --no-web-resources-cdn
./package.sh
./selftest.sh
```

- `package.sh` descarga Electron si falta, comprueba su suma y crea `build/Prueba-High-Sierra-Intel.dmg`.
- `selftest.sh` abre la app, proyecta, mide y se cierra sola. Deja el registro y dos capturas en `build/selftest`.

## Probar en la iMac

1. Conectar el proyector y copiar el `.dmg`.
2. Arrastrar la app a Aplicaciones. La primera vez, abrirla con clic derecho > Abrir, porque no está notarizada.
3. Elegir la pantalla del proyector, hacer clic en cada línea y pulsar «Medir 10 segundos».
4. Fotografiar los resultados.

## Qué se espera

| Medida | Meta |
|---|---|
| Del clic a la pantalla | Mediana menor de 100 ms |
| Fluidez en una pantalla de 60 Hz | 55 cuadros por segundo o más, casi sin cuadros lentos |
| Gráficos | Composición y WebGL `enabled`, no por software |
| Salida | Cubre todo el proyector, sin barra de menús |
| Texto | Ñ, acentos y signos correctos |
| Intentos de usar internet | 0 |
