# Formato de respaldo soberano M5 v1

[English y tablas exactas de bytes](../../SOVEREIGN_BACKUP_FORMAT.md)

Especificación previa. Enteros sin signo en big endian. Cada contexto ASCII termina en NUL. Conservar entropía original y HKDF-SHA256 con salt `autarke/v1/root`. Authority es semilla Ed25519, Backup e History entran por separado en DeriveKeyPair X25519 RFC 9180. ID soberano SHA-256 de la pública Authority, distinto del UUID operativo M4. Públicas de 32 bytes y firmas de 64.

| Material | Permiso |
| --- | --- |
| Password/Vault | Derivación y acceso operativos M4 |
| Semilla de firma de instalación certificada | Firmar respaldos/eventos y cifrar con públicas autorizadas |
| Privada Authority | Firmar manifiestos, certificados y cortes históricos |
| Privada Backup | Descifrar respaldo y obtener adjuntos históricos aún cifrados |
| Privada History | Descifrar eventos |
| Públicas | Verificar y cifrar |

Manifiesto `authority[32] || backup[32] || history[32] || firma[64]`. Firma Authority sobre `autarke/m5/manifest\0` y primeros 96 bytes. Certificado `device[32] || serial aleatorio[16] || permisos[1]=3 || firma[64]`. Firma Authority sobre `autarke/m5/device\0 || SHA256(manifiesto) || primeros49`. La restauración verifica manifiesto completo contra la frase, y el uso ordinario contra su vinculación local. Semilla de dispositivo aleatoria nueva y excluida del respaldo.

Cabecera de 54 bytes `AUTARK5\0[8] || versión:u16=1 || tipo:u8 || modo:u8=0 || KEM:u16=0x0020 || KDF:u16=1 || AEAD:u16=3 || longitud:u32 || enc[32]`. Tipos 1 respaldo y 2 evento. Longitud de cifrado con etiqueta de 16 bytes, máximo 64 MiB + 16. Sin datos sobrantes. HPKE Base, una operación con secuencia cero y encapsulación nueva. info `autarke/m5/backup\0` o `autarke/m5/event\0`, AAD cabecera completa.

Cuerpo descifrado `manifiesto[160] || certificado[113] || firma[64] || JSON`. Firma de dispositivo sobre `info || manifiesto || certificado || bytes JSON exactos`. JSON de respaldo con `created` (segundos Unix u64), `reference` (16 bytes aleatorios en hex minúsculo), `vault` (esquema M4), `ledger` (obligatorio, `null` para un respaldo solo operativo, o un objeto Ledger). Un objeto Ledger requiere `frames` (un array de tramas en hex minúsculo). El campo opcional `anchor` puede omitirse o ser `null`; ambas representaciones indican ausencia de ancla. Los lectores compatibles deben aceptar ambas y los escritores pueden emitir cualquiera. Un `anchor` no nulo debe codificar el ancla de continuidad firmada en hex minúsculo y cumplir las validaciones estructurales, de firma y de continuidad vigentes. Rechazar duplicados, desconocidos, Unicode/números inválidos y límites excedidos. Verificar identidad, autor, firma, esquema y cadena antes de aplicar. Sin claves privadas ni contraseñas deterministas calculadas. Tamaño, cabecera, nombre y fechas del sistema visibles. Fechas no prueban actualidad.

Transacciones: un reemplazo atómico del estado cifrado coordina bóveda, certificado, política y tramas. Leer aún esquema M4. Exportación sin sobrescritura, temporal cifrado 0600 sincronizado y publicación atómica. La intención cifrada persistente guarda los nombres de archivo generados y los digests SHA-256 de las salidas cifradas para resolver interrupciones antes de confirmar el evento externo. Las rutas absolutas se excluyen de la intención. Reportar publicaciones parciales. Importar solo tras verificación y autorización, con claves nuevas de instalación y limpieza compensatoria de elementos Keychain nuevos si no se publica estado.

El contenedor local v2 conserva magic, longitudes, suite AES-GCM y clave HKDF de M4 con versión `2` autenticada. JSON local `vault`, `manifest`, `certificate`, `policy`, `retentionDays` (opcional), `ledger` y `pending` (opcional). Metadatos públicos y tramas cifradas en hex minúsculo. `pending` guarda nombres generados y SHA-256 de salidas cifradas exactas. La intención persiste con todas las políticas de retención. Se resuelve seleccionando los resultados y comparando los digests, o autorizando con la frase un evento de interrupción. Un respaldo correcto con el historial desactivado limpia la intención sin agregar un evento de respaldo. Ninguna opción borra archivos externos. JSON combinado limitado a 16 MiB. Excederlo impide guardar y conserva cifrado anterior.
