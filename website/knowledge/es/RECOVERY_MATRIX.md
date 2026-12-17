# Matriz de recuperación

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Cómo leer la matriz {#read}

**R** recuperable dentro del material indicado. **P** parcialmente recuperable. **C** condicionado. **N** no recuperable con esos materiales. **V** no verificado como procedimiento operativo autónomo. Supone que son copias propias, soportadas y sin errores; si hay dudas usa el caso enlazado y preserva los originales.

## Materiales y resultados {#matrix}

| Material | Deterministas | Convencionales | Metadatos | Revisiones | Ledger | Configuración local | Clave de dispositivo | Caso |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Frase + parámetros exactos | R | N | P | C | N | N | N | [R07](RECOVERY_GUIDE.md#r07) |
| Frase sin parámetros ni copias | N | N | N | N | N | N | N | [R07](RECOVERY_GUIDE.md#r07) |
| Dispositivo operativo y autorizado sin frase | R | R | R | P | N | C | C | [R05](RECOVERY_GUIDE.md#r05) |
| Frase + respaldo completo M5 autenticado | C | C | R | P | C | N | N | [R01](RECOVERY_GUIDE.md#r01) |
| Frase + dos partes compatibles autenticadas | C | C | R | P | C | N | N | [R02](RECOVERY_GUIDE.md#r02) |
| Frase + una sola parte sin copia ni parámetros | N | N | N | N | N | N | N | [R04](RECOVERY_GUIDE.md#r04) |
| Respaldo M5 sin frase ni dispositivo operativo | N | N | N | N | N | N | N | [R06](RECOVERY_GUIDE.md#r06) |
| Frase + respaldo M5 histórico compatible | C | C | P | P | C | N | N | [R11](RECOVERY_GUIDE.md#r11) |
| Frase + historial cifrado aislado | N | N | N | N | V | N | N | [R17](RECOVERY_GUIDE.md#r17) |

## Condiciones {#conditions}

La copia solo recupera lo que conserva. Para las deterministas, deben estar disponibles los parámetros de la entrada, y para las convencionales su valor guardado. Los conjuntos retenidos pueden no cubrir todas las revisiones históricas. Ledger requiere frase e inclusión de los eventos. Las preferencias locales del dispositivo operativo solo son consultables en ese entorno. La clave de dispositivo instalada sigue operativa localmente si se autoriza; no es exportable por este flujo. Una restauración M5 crea otra identidad de dispositivo certificada. `V` evita prometer una importación genérica de Ledger aislado.
