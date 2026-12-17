# Implementaciones y conformidad

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Matriz de alcance de código y pruebas, sin certificación externa. «Referencia» significa que expone capacidades de prueba, no que sea una aplicación de producción.

## Matriz de conformidad {#matrix}

| Implementación | Raíz, derivación y perfiles | Bóveda local | Respaldo / Shamir / Ledger | Evidencia y plataforma |
| --- | --- | --- | --- | --- |
| Rust Core | BIP39 y siete sectores en adaptador de prueba; domain-v1 y cuatro perfiles | v1/v2 con features pertinentes | Implementación M5 con feature sovereign | Cargo en macOS arm64, vectores y Rust/Python |
| Python | Python referencia v1; CLI M3 interactivo sin trazas | Oráculo parcial en pruebas, sin cliente de bóveda | Referencia M5 y CLI lector; no importa a la app | Python preparado en macOS arm64 |
| JavaScript HTML M3 | BIP39, sector Password, domain-v1 y cuatro perfiles | — | — | HTML local probado con Chromium/WebKit; Safari con alcance limitado, Firefox sin prueba completa |
| App macOS experimental | Enrolamiento y operaciones M4/M5 mediante Core | v1/v2, Keychain y transacciones | M5 habilitable, lectura, exportación y restauración en destino vacío | Mac arm64 firmado, mínimos e Intel no comprobados |

**Perfiles documentales propuestos:** derivación v1 exige reproducir resultados y rechazos del contrato v1; lectura M5 verifica identidad, firma y esquema antes de exponer texto; reconstrucción M5 exige concordancia de partes y produce cifrado. Un perfil parcial declara su alcance y nunca reclama que surgió autenticidad por reconstruir bytes.

Un objeto Ledger requiere `frames` (un array de tramas en hex minúsculo). El campo opcional `anchor` puede omitirse o ser `null`; ambas representaciones indican ausencia de ancla. Los lectores compatibles deben aceptar ambas y los escritores pueden emitir cualquiera. Un `anchor` no nulo debe cumplir las validaciones estructurales, de firma y de continuidad vigentes. El respaldo debe conservar el campo superior `ledger`, que puede valer `null`.

## Herramientas, entradas y salidas {#tools}

- `recovery.html` abre localmente por `file://` con Web Crypto. Contrasta su suma con referencia auténtica. Deriva únicamente un resultado determinista con frase ficticia y parámetros exactos. Rechaza si no hay Web Crypto. El navegador no abre contenedores M5.
- `recovery_cli.py --lang es` requiere Python con requisitos M3 y terminal interactiva. La frase no se pasa como argumento. `MOSTRAR` muestra el resultado; Enter lo descarta. La terminal o el sistema pueden retener una salida visible.
- `sovereign_recovery_cli.py --lang es` requiere un entorno Python separado con requisitos M5. Admite un sobre completo, dos partes distintas del mismo conjunto o las tres verificadas. Tras autenticación con la frase presenta fecha y recuentos; `MOSTRAR` muestra JSON sin escribir archivos ni instalar una bóveda. No pases secretos por tuberías o chat.
- Los adaptadores Rust/Python de `--public-test-vectors` muestran intermedios y se reservan para casos ficticios. El cliente nativo necesita firma y permisos válidos para Keychain; no se puede sustituir por una vista ad hoc para validar autenticación.

[Verificación y preparación](verification.md) · [Formatos](formats.md).
