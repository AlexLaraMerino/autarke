# Paquete cifrado y tramas v1

[English](../../SYNC_PACKAGE_FORMAT.md) · [Codificación común](NETWORK_PROTOCOL.md)

## Archivo manual

Extensión `.autarkesync`. Bytes exactos `"AUTKSYN\0"[8] || u16be(1) || u32be(N) || signed_kind6[N]`. N 1..32 MiB, rechazar magia/versión desconocida, truncado, bytes posteriores y objetos duplicados. Cuerpo tipo 6 `[mid:b32,pid:b32,head:b32,recipient_cert:b32,sender_cert:b32|null,purpose:u8,enc:b32,ct]`. pid independiente del CSPRNG. Uso 0 bootstrap firmado por Authority (sender null) a destinatario ya certificado: certificados, autoridades, envoltura propia y checkpoint. Uso 1 firmado por dispositivo activo con permiso 0, destinatario también activo/certificado en esa cabecera; checkpoint requiere permiso 2. Puede llevar declaraciones actuales, envoltura propia firmada por Authority, snapshot designado y eventos. Destinatario exacto antes de abrir. Bootstrap se verifica con Authority fijada; archivo de dispositivo con cabecera desconocida queda acotado y pendiente hasta verificar autoridades/certificados. El archivo no establece una raíz nueva.

HPKE al transporte del destinatario, `info=D("package")`, `AAD=D("package-aad")||C([1,mid,pid,head,recipient_cert,sender_cert,purpose])`. Cabecera exterior validada estructuralmente, los campos semánticos van vinculados por firma/HPKE. Claro `C([1,[[object_type:u8,bytes:bstr],...]])` por `(object_type,H(bytes))` ascendente, ≤4096; 1 certificado, 2 autoridad, 3 evento, 4 envoltura, 7 snapshot. Validar todas las dependencias antes de aplicar el lote. Prerrequisitos válidos que falten pueden esperar dentro de límites sin cambios del estado actual. Repetición exacta no cambia estado. Otra carga con mismo remitente/cabecera/pid se rechaza; caché ≤4096 pids por cabecera. La deduplicación de estado/eventos sigue impidiendo mutación si salió de caché. Rechazar destinatarios ajenos, cabeceras obsoletas conocidas y cargas no permitidas. Importación explícita, sin temporal en claro. USB y AirDrop son traslados sin confianza implícita, AirDrop sin garantía offline. Tamaño, nombres, fechas y digests públicos de certificados pueden correlacionar archivos.

Tras un cambio de cabecera, Authority puede preparar archivos de propósito 0 para cada destinatario activo que pueda estar desconectado. Se entregan mediante intercambio local explícito de archivos. Una cadena que exceda un archivo puede repartirse en varios de propósito 0, firmados individualmente para la misma cabecera y destinatario. Verificar y acumular los prerrequisitos públicos bajo el límite de cadena pública. Aplicar solo con cadena, envoltura y snapshot completos y válidos. El propósito 1 puede entregar material de una cabecera que el receptor ya verificó. Los pares actualizados dejan de servir operaciones de cabeceras anteriores y no recurren a infraestructura externa.

## Trama TLS

`u32be(N)||C([kind:u8,payload])` exacto N≤512 KiB, flujo ordenado fiable, 15 s por trama, cierre tras 60 s de inactividad. Tipos 1 Hello, 2 desafío, 3 prueba y 4 confirmación según emparejamiento, antes de datos. Tras autenticación mutua y consentimiento:

| Tipo | Payload exacto | Regla |
| --- | --- | --- |
| 10 inventario | `[1,head,epoch,snapshot_hash,frontier:[b32]]` | ≤4096 hashes distintos ordenados, cabecera actual |
| 11 solicitud | `[1,[[type:u8,hash:b32],...]]` | ≤64, orden por tupla, tipos del archivo, objetos/prerrequisitos autorizados |
| 12 objetos | `[1,[[type:u8,bytes:bstr],...]]` | ≤64, orden por tupla del archivo, sin snapshot inline |
| 13 trozo de snapshot | `[1,head,hash,total:u32,offset:u32,bytes:bstr]` | Hash firmado, total ≤16 MiB+256, offset inicia en cero, contiguos no vacíos ≤256 KiB, una transferencia, se solicita con 11 tipo 7. Temporal cifrado; descartar al desconectar |
| 14 resultado | `[1,head,code:u8,refs:[b32]]` | 0 confirmado, 1 duplicado, 2 faltan prerrequisitos, 3 revisión/bloqueo, 4 inválido. ≤64 refs ordenadas; sin detalles privados |

Hasta cuatro handshakes, dos flujos admitidos y 20 tramas/s/flujo con ráfaga ≤10. Cerrar ante exceso sostenido, bytes inválidos o cambio de ruta, permiso o cabecera. Inventario de unión única de tips de evento activos (vacío si hay solo padres sintéticos). Solicitudes acotadas y nueva verificación. Solo misma cabecera, ningún inventario a no reconocidos, revocados o no emparejados. Ante discrepancia detener datos vivos y verificar ascendencia mediante bootstrap explícito. ACK acredita solo estado local tras transacción. Sin compresión, rutas arbitrarias, RPC remoto ni operaciones en claro.

### Ejemplo de framing

Inventario con frontera vacía y cabecera, época y hash del snapshot compuestos respectivamente por 32 bytes repetidos 11, 22 y 33 (hex). Payload de 107 bytes. Trama completa hex, reemplazando cada corchete por 32 bytes iguales: `0000006b 82 0a 85 01 5820 [11×32] 5820 [22×32] 5820 [33×32] 80`. Ejemplo de framing únicamente; los hashes ilustrativos no autorizan un estado.
