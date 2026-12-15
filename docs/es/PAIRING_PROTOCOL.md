# Emparejamiento y autenticación mutua v1

[English](../../PAIRING_PROTOCOL.md) · [Codificación común](NETWORK_PROTOCOL.md)

El consentimiento para comunicar es local. Antes del QR, ambos dispositivos deben conocer manifiesto y cabecera de autoridad iguales y estar certificados y activos allí. Si faltan, se verifica un bootstrap firmado por Authority y se completa el alta separadamente. El QR jamás transporta frase, privadas ni claves operativas permanentes.

## TLS y pinning

TLS hoja única X.509 v3 autofirmada Ed25519 con pública de firma en SPKI (RFC 8410). Emisor/sujeto iguales, un CN con ID completo de instalación hex minúsculo. Serie positiva mínima 1..2^159−1, vigencia UTC 2020-01-01 00:00:00Z a 2099-12-31 23:59:59Z con elección RFC 5280, sin extensiones ni ID únicos. OID 1.3.101.112 y parámetros ausentes en todas las apariciones. Solo DER. Verificar autofirma, CertificateVerify, Finished, vigencia con reloj local (si falla, corregirlo offline), roles, ALPN y coincidencia SPKI única con certificado soberano activo con permiso 0. La autoridad es el manifiesto fijado y su lista actual. Fijar ID de certificado invitador del QR; en sesiones ordinarias, ambos deben reconocer el par aprobado localmente. Sin almacén público, resolución DNS, SNI, excepciones de certificado, OCSP o AIA externos. Sin datos de aplicación previos a TLS ni 0-RTT. [RFC 8410](https://www.rfc-editor.org/rfc/rfc8410.html) · [RFC 5280](https://www.rfc-editor.org/rfc/rfc5280.html)

## QR y mensajes

Modo bytes del QR `C([1,0,qid:b16,token:b24,inviter_cert:b32,head:b32,120,locator])`. qid/token aleatorios independientes y solo en memoria; máximo 256 bytes. Localizador `[0,ip:b4|b16,port:u16]` (puerto 1..65535 y ámbito IPv6 seleccionado localmente) o `[1,instance:b16]` (instancia Bonjour temporal hex minúscula). Caduca a los 120 s monótonos del invitador y del intento del lector desde escaneo; bloquear, suspender, cambiar red o cancelar lo invalida. El token temporal no sustituye membresía, prueba de posesión ni comparación humana.

Tramas según [SYNC_PACKAGE_FORMAT](SYNC_PACKAGE_FORMAT.md), tipos 1–3 y confirmación 4 antes de datos. Rol 0 invitador/servidor, 1 lector/cliente. Cliente envía primero en cada ronda. Sesión ordinaria usa qid y token null y las mismas pruebas.

1. `Hello=[1,role,mid,head,cert_id,n:b32,qid:b16|null,token:b24|null]`, n aleatorio fresco. Solo rol 1 presenta token en QR. Verificar identidad TLS, cabecera/manifiesto, token, caducidad y roles. Reclamar y consumir atómicamente el ticket al primer Hello correcto autenticado, incluso si se cancela después. Para reintentar generar otro QR.
2. `T=H(D("pair-transcript")||C([Hello_0,Hello_1]))`. `E=TLS-Exporter("EXPORTER-Autarke-M6-v1",T,32)` del handshake completo. Cada rol r envía `[1,r,enc:b32,ct:b48]` con desafío aleatorio b32 cifrado por HPKE para el transporte del otro. `info=D("pair-proof")||C([T,E,r])`, `AAD=C([1,r,cert_0,cert_1])`. Cada rol responde `[1,r,proof:b32]` con `H(D("pair-answer")||C([T,E,r,peer_challenge]))`. Comparar en tiempo constante y cancelar ante error.
3. En QR mostrar los cinco primeros caracteres hex mayúsculos (20 bits) de `H(D("pair-sas")||C([T,E,challenge_0,challenge_1]))`. Comparación presencial o por canal independiente y confirmación en ambos. Tras confirmar enviar tipo 4 `[1,role,true,H(D("pair-confirm")||C([T,E]))]` dentro de TLS. Persistir ID del certificado aprobado solamente bajo manifiesto fijado. Dos confirmaciones habilitan intercambio; un fallo puede dejar una aprobación unilateral y el siguiente intento se detiene hasta completar el consentimiento. Sesión ya emparejada verifica ambas aprobaciones y omite SAS y tipo 4. Revocar o cambiar certificado elimina consentimiento.

Una invitación y un emparejamiento activos por instalación, cuatro Hello autenticados/minuto, cuatro TLS simultáneos y diez segundos por handshake. Replay, QR sustituido y SAS discrepante se rechazan. Persisten riesgo de retransmisión óptica por autorizado comprometido o comparación engañada. Web crea tres variantes pixel art locales del centauro oficial, elegidas al azar sin significado criptográfico. Conservar márgenes, contraste, patrones esenciales y QR convencional alternativo. M6.4 valida lectura real.

```mermaid
sequenceDiagram
  participant A as Invitador
  participant B as Lector
  A-->>B: QR único, 120 s
  B->>A: Iniciar TLS 1.3 mutuo con dos pines
  B->>A: Hello y pruebas HPKE vinculadas
  A->>B: Comparación SAS y consentimiento mutuo
  B->>A: Sincronización autorizada y acotada
```
