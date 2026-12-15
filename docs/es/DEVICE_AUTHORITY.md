# Identidad de instalación y autoridad soberana

[English](../../DEVICE_AUTHORITY.md) · [Codificación común](NETWORK_PROTOCOL.md)

## Certificados y matriz de permisos

Usar bytes exactos del manifiesto M5 autenticado `M`, `mid=H(M)`, identidad soberana `H(M.authority_pk)`. Fijar `M` derivado localmente de la frase o de la instalación M5 autenticada; un par o QR no lo sustituye. Cada instalación obtiene semilla Ed25519, clave privada X25519 y serie b16, independientes y aleatorias del SO. Tipo 1 firmado por Authority, cuerpo `[mid:b32,serial:b16,sign_pk:b32,transport_pk:b32,mask:u16,m5_cert_hash:b32|null]`. ID de instalación `H(D("installation")||C([mid,serial,sign_pk,transport_pk]))`; listas y firmas vinculan el ID del certificado completo. Bits 0 participar/leer, 1 escribir (requiere 0), 2 transferir el snapshot firmado (requiere 0). Rechazar bits desconocidos, ausencia del 0 y claves/series duplicadas. Certificado válido no equivale a pertenencia activa. Cambiar permisos requiere nueva identidad de instalación y retirar la anterior.

| Titular | Puede hacer | Autorización adicional |
| --- | --- | --- |
| Semilla privada Authority transitoria | Certificar, autorizar estado y snapshot, revocar, conciliar bifurcaciones y autorizar épocas | Clave destinataria o artefacto de recuperación para abrir épocas |
| Instalación activa con 0 y S/D | Recibir estado y generar anuncios | 1 para editar y 2 para transferir snapshot |
| Instalación activa con 1 | Firmar/cifrar eventos autorizados | Decisión explícita en conflictos sensibles; Authority para miembros |
| Instalación activa con 2 | Enviar el snapshot firmado existente | Authority para cambiarlo |
| Privada de transporte | Abrir envolturas/paquetes propios y probar posesión | Pertenencia activa, firma y claves de época |
| Semilla de firma sola | Firmar y probar posesión | Prueba de transporte, lista activa y claves de época |
| Password/Vault Key | Derivar v1 y operar sobre bóveda local | Claves de época y destinatarios privados soberanos, separados |
| Privadas Backup/History | Sus destinatarios M5; Backup también el compañero M6 | Ceremonia soberana y nuevo alta para épocas futuras |
| Público o dispositivo revocado | Verificar información pública y conservar lo ya observado | Sin nuevos permisos para ID retirado |

Actualización M5 exige frase y prueba de posesión de la firma anterior. Puede conservar Ed25519 en su instalación original sin revocar, crear X25519 nuevo y enlazar `m5_cert_hash=H(certificado_M5_exacto)`; verificar por separado el certificado M5 y la clave pública coincidente. No cambia bytes ni permisos M5. Un alta nueva genera ambas claves. Las privadas de dispositivo/época se custodian localmente, sin sincronización y con presencia de usuario (macOS Data Protection, WhenUnlockedThisDeviceOnly); bloqueo invalida copias transitorias. Frase y privadas soberanas son transitorias. Sin alternativa de custodia más débil.

## Prueba de alta

En una ceremonia local bajo control del propietario, fijar el cuerpo candidato tipo 1 `B` del manifiesto conocido. El lado de autoridad genera dos b32 aleatorios independientes y no cero `r` y `q`. Enviar `C([B,r,enc,ct])`, con HPKE que sella los 32 bytes exactos q a B.transport_pk usando `info=D("enroll-proof")` y `AAD=C([B.mid,H(C(B)),r])`. El candidato comprueba que B coincide con sus claves y ámbito propuestos, abre el reto y devuelve `C([r,q,sig])`, con `sig=Ed25519.Sign(sign_sk,D("enroll-proof")||C([B,r,q]))`. El lado de autoridad verifica B, r y q exactos del intento pendiente y la firma con B.sign_pk antes de certificar, con aprobación expresa del propietario. El reto de un uso caduca en 120 segundos de reloj monotónico. Cancelación, discrepancia o caducidad limpian estado transitorio y exigen valores aleatorios nuevos. El intercambio no contiene claves privadas ni frase.

## Estado tipo 2 y frontera causal

Cuerpo firmado por Authority `[mid,parents:[b32],mode:u8,epoch:b32,epoch_commit:b32,active:[cert_id:b32],retired:[b32],retired_sign:[b32],retired_transport:[b32],cuts:[[parent:b32,frontier:[event_hash:b32]]],snapshot_hash:b32]`. Padres, listas de ID, claves retiradas y fronteras son conjuntos estrictamente ordenados; cuts se ordena por padre. Época b32 aleatoria nueva y no cero. Modo 0 génesis sin padres/cortes, con importación local revisada. Modo 1 actualización lineal con un padre y su corte. Modo 2 conciliación con 2..8 padres incomparables y sus cortes, autorizada con frase. Límites 16 activos, 1024 retirados, 4096 hashes por corte, objeto firmado de autoridad 2 MiB y cadena pública verificada local ≤4096 estados/64 MiB. Al agotar el límite detener el avance y revisar con el propietario archivado o migración, sin olvidar retiradas conocidas. Las listas de retirados conservan ID, firma y transporte originales verificables por certificados históricos. Deben incluir todas las retiradas y la unión de las listas de los padres. Ningún ID ni clave activa puede intersectar esas listas. Antes de certificar, el propietario verifica posesión mediante firma y desafío HPKE. Verificar ascendencia completa, certificados y vínculo de snapshot. Prerrequisitos desconocidos se solicitan de forma acotada o se reciben en archivo verificado; el estado no avanza con ramas desconocidas.

Cada corte identifica el conjunto máximo exacto de eventos anteriores elegido y revisado. Con el grafo completo solo se admitió su cierre ancestral. Sin los padres históricos, aplicar el snapshot autenticado y no importar cargas antiguas. Incertidumbre por falta de ascendencia no equivale a aprobación. Eventos tardíos fuera del corte, de dispositivo revocado u honesto desconectado, se ponen en cuarentena cifrada acotada o se rehúsan al superar el límite; los efectos aprobados se vuelven a expresar explícitamente como eventos actuales. Una bifurcación válida incompatible congela la sincronización de ramas y preserva los datos locales. La conciliación con frase cubre todas las cabeceras incompatibles localmente conocidas, conserva toda revocación conocida y elige snapshot revisado y época nueva. Una nueva bifurcación vuelve a congelar. Rechazar rollback respecto de cabecera/retiradas conocidas. Una instalación restaurada antigua queda offline hasta verificar una referencia reciente independientemente retenida.

Ejemplo A→B revoca D en {x}. y, descendiente posterior fuera del corte, se pone en cuarentena al conocer B aunque un par desconectado lo hubiera aceptado. Si B y C divergen y C también revoca E, la conciliación D′ conserva ambas revocaciones, retira ambas parejas de claves y cambia la época. Reincorporar un dispositivo físico recuperado exige claves y serie completamente nuevas; revisar cambios antiguos en solo lectura antes de reemitirlos. Una frase comprometida permite ejercer Authority y requiere migrar la identidad y rotar contraseñas externas.

```mermaid
flowchart LR
  A[Autoridad conocida A] --> B[Rama B revoca D]
  A --> C[Rama C revoca E]
  B --> M[Conciliación autorizada]
  C --> M
  M --> N[Época nueva con D y E retirados]
```
