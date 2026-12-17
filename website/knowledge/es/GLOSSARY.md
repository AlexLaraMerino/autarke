# Glosario operativo

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Frase de recuperación · Recovery phrase {#phrase}

24 palabras inglesas BIP39 que representan entropía y checksum.

## Dominio canónico · Canonical domain {#domain}

Resultado de domain-v1 usado en la derivación, no necesariamente la URL visible.

## Revisión · Revision {#revision}

Parámetro de derivación u32 positivo que cambia la contraseña derivada.

## Perfil · Profile {#profile}

Identificador v1 de alfabeto, longitud y composición.

## Bóveda · Vault {#vault}

Almacén cifrado local de registros; incluye valores convencionales y parámetros.

## Contenedor · Envelope {#envelope}

Archivo portátil M5 cifrado y firmado, recuperable con la frase correspondiente.

## Parte · Share {#share}

Evaluación del esquema 2 de 3 sobre el contenedor cifrado, identificada por conjunto e índice.

## Manifiesto soberano · Sovereign manifest {#manifest}

Claves públicas y firma de identidad M5 que enlazan autoridad, respaldo e historial.

## Ledger · Ledger {#ledger}

Cadena autenticada de eventos cifrados que no guarda contraseñas antiguas.

## Intención pendiente · Pending intent {#intent}

Registro local cifrado de nombres y digests esperados durante exportación.

## Llavero · Keychain {#keychain}

Custodia de material operativo en macOS, con autorización de presencia de usuario.

## Compactación · Compaction {#compaction}

Corte autorizado con frase que elimina un prefijo de eventos retenidos.

## Suma SHA-256 · SHA-256 digest {#digest}

Permite comparar bytes con una referencia, sin demostrar origen por sí sola.

## Retroceso · Rollback {#rollback}

Sustitución por un estado antiguo que puede verificar si no hay expectativa de frescura.
