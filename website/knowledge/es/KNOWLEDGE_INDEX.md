# Autarké Knowledge

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Empieza aquí {#start}

**Experimental · Usa solamente datos ficticios. El uso con credenciales reales no está autorizado.** Knowledge 1.0.0 cubre M0–M5, con los límites de [estado](FEATURE_STATUS.md).

- [Primeros pasos](GETTING_STARTED.md) y [manual de usuario](USER_GUIDE.md)
- [Respaldos](BACKUP_GUIDE.md) y [portabilidad](DATA_PORTABILITY.md)
- [Recuperación R01–R17](RECOVERY_GUIDE.md) y [matriz de materiales](RECOVERY_MATRIX.md)
- [Respuesta a incidentes I01–I12](INCIDENT_RESPONSE.md), [seguridad](SECURITY_GUIDE.md) y [diagnóstico](TROUBLESHOOTING.md)
- [FAQ](FAQ.md) y [glosario](GLOSSARY.md)
- [Configuración de Virgil](VIRGIL_PROMPT.md)

## Consulta sin conexión {#offline}

Descomprime el Knowledge Kit y abre este índice en un lector Markdown o editor de texto local. Las referencias entre guías son relativas. Compara primero la suma del ZIP con una referencia obtenida por un canal de confianza. Tras extraerlo, verifica los archivos contra `MANIFEST.sha256`. Una suma que viaja con la misma descarga solo permite detectar discrepancias respecto a ese valor. Conserva `VERSION.txt`, el manifiesto y `LICENSE.txt` con tus copias. Para conservar herramientas y código por separado, sigue la guía de [portabilidad](DATA_PORTABILITY.md). La biblioteca educativa de soberanía digital W2.1 es otra colección y se puede leer por separado.

## Herramientas del kit {#tools}

La carpeta `tools/` del ZIP contiene el HTML M3, los dos CLI, sus fuentes Python, el diccionario con aviso y los vectores ficticios. Desde esa carpeta se aplican los comandos indicados para la raíz. Antes de desconectar, crea un entorno venv de M3 e instala `reference/python/requirements.txt`; para M5 prepara otro entorno con `reference/python/requirements-m5.txt` y la ruta `build/m5-python` del procedimiento. El kit no incorpora intérpretes, ruedas Python, compilador ni instalador macOS. El HTML standalone no necesita dependencias de ejecución aparte de un navegador compatible.
