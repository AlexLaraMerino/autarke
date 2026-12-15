# Recuperación soberana M5

[English](../../SOVEREIGN_RECOVERY.md)

Usar instalación desechable y offline. Seleccionar contenedor completo o dos fragmentos distintos del mismo conjunto. Con tres partes exigir coherencia. Distinguir estructura de recuperación autenticada. Leer frase de 24 palabras sin eco y derivar claves temporales. Antes de importar, verificar y mostrar solo conteos y fecha. Un respaldo puede omitir cambios posteriores. Autorizar importación en instalación vacía y certificar clave de dispositivo nueva. Conservar respaldo original hasta comprobar bóveda, credenciales e historial. Guardar frase aparte. Nunca usar frase de prueba para datos reales.

## Terminal independiente

Prepara las dependencias antes de desconectar. Ejecuta desde la raíz del proyecto:

```sh
python3 -m venv build/m5-python
build/m5-python/bin/python -m pip install -r reference/python/requirements-m5.txt
build/m5-python/bin/python sovereign_recovery_cli.py --lang es
```

Indica la ruta de un respaldo completo, dos rutas de fragmentos del mismo conjunto o las tres para comprobar coherencia. Introduce la frase cuando se solicite. La salida habitual indica el resultado de la comprobación, los recuentos y la fecha. Escribe `MOSTRAR` solo para ver el JSON en claro y los eventos históricos. El historial del terminal, una grabación y la memoria pueden conservar el contenido. La herramienta no escribe archivos de exportación. Para probar con entradas públicas, usa el [vector congelado](../../tests/vectors/sovereign-m5-v1.json).

En el panel de macOS elige el respaldo completo o los fragmentos, verifica, revisa el resumen, vuelve a introducir las palabras y autoriza expresamente la recuperación en una instalación vacía. La aplicación vuelve a verificar el mismo cifrado antes de confirmar. Conserva copias independientes hasta verificar la nueva instalación.

## Verificación tras recuperar en macOS

Cierra y reabre la instalación nueva, desbloquea con macOS y compara los registros y el historial incluido. Debe haber una nueva clave pública de dispositivo certificada. En QA, el [registro de aceptación](M5_ACCEPTANCE.md) documenta las cuatro rutas firmadas con el archivo entero y cada pareja. Las cuatro restauraciones firmadas usaron un vector convencional. Un respaldo más completo de la aplicación migrada y firmada se autenticó de forma independiente y sus tres revisiones deterministas coincidieron con M3.
