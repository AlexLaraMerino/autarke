# Formatos binarios, autoridad y Ledger

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Guía de lectura del contrato.** Enteros sin signo, big-endian. Los tamaños incluyen bytes, sin padding adicional. En los contextos M5, `\0` representa un único byte NUL. El kit conserva los formatos normativos y sus esquemas exactos.

## Disposición de bytes {#layout}

```text
vault.bin v1/v2
0       8       10      12      16          48        60           60+N
magic8 | ver:u16 | suite:u16 | N:u32 | salt[32] | nonce[12] | ciphertext[N] | tag[16]

manifest = authority_pk[32] || backup_pk[32] || history_pk[32] || signature[64]
cert     = device_pk[32] || serial[16] || permissions:u8=3 || signature[64]

AUTARK5 envelope
0       8        10   11   12      14      16       18      22       54
magic8 | ver:u16 | kind:u8 | mode:u8 | kem:u16 | kdf:u16 | aead:u16 | C:u32 | enc[32] | ciphertext[C]

AUTKPART
magic8 || version:u16 || set[16] || index:u8 || total:u8 || threshold:u8
       || N:u32 || share[N] || SHA256(all preceding bytes)[32]

Ledger frame = event_id[16] || previous_hash[32] || certificate[113]
               || C:u32 || kind_2_envelope[C] || device_signature[64]
Ledger anchor = next_previous_hash[32] || authority_signature[64]
```

## Bóveda local y transacciones {#vault}

Magic `AUTARKE\0`, suite 1, AES-256-GCM. N es longitud de JSON/cifrado sin tag, 1..16 MiB. AAD son los 60 bytes de cabecera. La clave operativa Vault de 32 bytes alimenta HKDF-SHA-256 con el salt de cabecera e info ASCII exacto `autarke/v1/vault-file` (sin NUL), salida 32. Salt y nonce se renuevan con CSPRNG. Autentica antes de analizar JSON; rechaza versiones, claves JSON, longitudes o esquemas inválidos. El esquema v1 guarda UUID y credenciales con límites específicos. El wrapper local v2 preserva el vault v1 más `manifest`, `certificate`, `policy`, `ledger`, `retentionDays` y `pending` según reglas de opcionalidad. El límite de 16 MiB aplica al JSON combinado.

La implementación macOS usa un bloqueo de archivo y compara el último cifrado para detectar estado obsoleto. Crea un temporal exclusivo cifrado en el mismo directorio, escribe y sincroniza, renombra y sincroniza directorio. Tras incertidumbre posterior al reemplazo, vuelve a leer y autentica. El paso atómico no protege contra cualquier fallo físico ni contra replay de un estado auténtico anterior. El enrolamiento interrumpido solo reanuda una etapa atribuible. Una exportación con intención conserva nombres y digests hasta resolver, sin sobrescribir archivos externos.

## Autoridad, sobre y autenticación {#sovereign}

Authority es semilla Ed25519; Backup y History alimentan llamadas X25519 `DeriveKeyPair` separadas. SHA-256 de la pública Authority identifica al soberano, distinto del UUID operativo. La semilla de dispositivo es fresca, certificada con permisos 3 (respaldo y eventos) y excluida del respaldo. Verifica manifiesto completo contra el derivado de la frase al restaurar, y contra el manifiesto vinculado al operar. M5 certifica instalaciones; emparejamiento, epochs y revocación M6 siguen pendientes.

```text
manifest signature: ASCII("autarke/m5/manifest\0") || manifest[0:96]
certificate signature: ASCII("autarke/m5/device\0") || SHA256(manifest) || cert[0:49]
envelope signature: info || manifest || certificate || exact_JSON_octets
frame signature: ASCII("autarke/m5/chain\0") || frame_without_signature
anchor signature: ASCII("autarke/m5/cut\0") || SHA256(manifest) || next_previous_hash
```

El magic del sobre es `AUTARK5\0`, versión 1. Kind 1 es respaldo y kind 2 evento. HPKE Base modo 0, KEM `0x0020` DHKEM(X25519, HKDF-SHA256), KDF 1 HKDF-SHA256, AEAD 3 ChaCha20-Poly1305. Una operación con encapsulación fresca y secuencia cero. AAD son los 54 bytes de cabecera. Info exacto `autarke/m5/backup\0` o `autarke/m5/event\0`. C incluye etiqueta de 16 bytes, máximo 64 MiB + 16; máximo de fichero 64 MiB + 70. Base cifra para el destinatario. Verificar identidad y autor depende de firmas de Autarké y certificados, además de AEAD. Tras abrir, exige `manifest[160] || certificate[113] || signature[64] || exact_JSON_octets` y valida firmas antes de aplicar el esquema. Respaldo: `created`, `reference`, `vault`, `ledger`. Rechaza códigos, campos duplicados o desconocidos e inconsistencias. No reserialices para verificar firma. [RFC 9180](https://www.rfc-editor.org/rfc/rfc9180.html#section-5.1.1)

## Partes distribuidas {#shares}

Versión 1, índices 1–3, total 3 y umbral 2. Divide únicamente el contenedor cifrado, sobre GF(2^8) módulo `0x11b` con coeficiente aleatorio uniforme independiente por byte. Cada parte ocupa N+65 bytes. Rechaza repeticiones, conjuntos distintos, cabeceras, tamaños y checksums incoherentes; con tres partes exige igualdad de las tres reconstrucciones. El checksum detecta corrupción accidental. Tras interpolar, comprueba el sobre y usa la frase para autenticar y descifrar. Una parte no reconstruye. El coste de espacio ronda tres veces el original; la prueba estructural al límite no verificó rendimiento de recuperación completa en todas las implementaciones.

## Ledger, cortes y completitud {#ledger}

La trama de evento enlaza SHA-256 de la trama completa anterior (32 ceros si no hay predecesor ni ancla), certifica autor y porta un sobre kind 2 para History. Comprueba ID único, orden, permisos y certificado interior/exterior coincidente. Schema: `id`, `previous`, `created`, `action`, `record`. No contiene contraseñas. Límites 4096 eventos y 8 MiB brutos. Sin historial por defecto; completo explícito y limitado a 1–3650 días en UI. Un corte exige frase y ancla de Authority; falta de autorización o interrupción preserva el estado comprometido anterior. Lectura histórica requiere autorización soberana. Cadena y firmas comprueban eventos presentes y orden; un prefijo antiguo puede verificar sin una cabeza externa de confianza. No demuestra omisiones ni inmutabilidad. [Amenazas](threats.md).

Un objeto Ledger requiere `frames` (un array de tramas en hex minúsculo). El campo opcional `anchor` puede omitirse o ser `null`; ambas representaciones indican ausencia de ancla. Los lectores compatibles deben aceptar ambas y los escritores pueden emitir cualquiera. Un `anchor` no nulo debe cumplir las validaciones estructurales, de firma y de continuidad vigentes. El respaldo debe conservar el campo superior `ledger`, que puede valer `null`.

## Hallazgos resueltos en W4.1 {#findings}

**W4-D01.** La redacción original daba a entender que `anchor` y `frames` eran obligatorios. Rust y Python leen respaldos autenticados con ambas representaciones de ausencia de ancla, y el codificador Swift omite el ancla nil. El propietario aprobó la regla anterior para conservar la compatibilidad con esos respaldos.

**W4-D02.** Un párrafo histórico español decía «ruta y digest». El texto corregido coincide con la especificación inglesa, el formato local v2 y `ExportIntent`: nombres de archivo generados y digests SHA-256 de las salidas cifradas, con las rutas absolutas excluidas de la intención persistente.
