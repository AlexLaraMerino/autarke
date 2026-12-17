# Formato Ledger M5 v1

[English](../../LEDGER_FORMAT.md)

Trama `id aleatorio[16] || previo SHA256[32] || certificado[113] || longitud:u32be || sobre tipo 2 || firma[64]`. Firmar `autarke/m5/chain\0` y bytes precedentes. Certificado de autor en la trama para verificar sin descifrar. Encadenar SHA-256 de trama completa y exigir IDs únicos. Previo inicial cero salvo ancla. JSON exacto `id`, `previous` (hex minúscula coincidente), `created` segundos Unix u64, `action` (`create`, `edit`, `renew`, `trash`, `restore`, `purge`, `backup`, `policy`, `compact`, `interrupt`) y `record` UUID o null. Registrar operación sin contraseñas calculadas, portapapeles o navegación. Solo clave History abre eventos.

Ancla `previo_de_primero[32] || firma[64]` de Authority sobre `autarke/m5/cut\0 || SHA256(manifiesto) || previo_de_primero`. Compactación exige frase incluso con política limitada. Política sin historial predeterminada, completo con aceptación expresa. Máximo 4096 eventos y 8 MiB. Corte/política atómicos con bóveda. Un prefijo antiguo puede verificar sin referencia de cabeza confiable. Borrado de sistema puede ignorar las reglas de la aplicación y no elimina copias.

La política limitada nativa selecciona 1–3650 días. Bajo autorización expresa con frase, se elimina el prefijo contiguo más antiguo cuyos tiempos preceden al corte. Las fechas son informativas y cambios de reloj pueden dejar entradas fuera del prefijo. Sin compactación en segundo plano ni custodia de privadas soberanas.

Un objeto Ledger requiere `frames` (un array de tramas en hex minúsculo). El campo opcional `anchor` puede omitirse o ser `null`; ambas representaciones indican ausencia de ancla. Los lectores compatibles deben aceptar ambas y los escritores pueden emitir cualquiera. Un `anchor` no nulo debe cumplir las validaciones estructurales, de firma y de continuidad vigentes. El respaldo debe conservar el campo superior `ledger`, que puede valer `null`.
