# Autarké Network v1 · borrador M6.1 para revisión

[English](../../NETWORK_PROTOCOL.md) · [Decisiones](DECISIONS.md) · 15 de diciembre de 2026

M5 se aceptó experimentalmente el 15 de diciembre de 2026. M6.1 especifica una propuesta para revisión del propietario. Cada instalación puede funcionar offline de forma autónoma. La red transporta cambios autorizados de credenciales de una identidad soberana. Carece de dispositivo maestro, cuentas, servidor central, Internet obligatorio, telemetría y proveedor externo de identidad o descubrimiento. Las 24 palabras permanecen en la instalación donde las introduce el propietario. Se conserva la compatibilidad con derivación v1, Ledger M5 y los bytes de sus respaldos.

| Área | Propuesta normativa |
| --- | --- |
| Identidad, permisos, miembros y bifurcaciones | [DEVICE_AUTHORITY](DEVICE_AUTHORITY.md) |
| Emparejamiento y autenticación mutua | [PAIRING_PROTOCOL](PAIRING_PROTOCOL.md) |
| Anuncios locales rotatorios | [DISCOVERY_PROTOCOL](DISCOVERY_PROTOCOL.md) |
| Eventos, almacenamiento y snapshots | [SYNC_EVENT_FORMAT](SYNC_EVENT_FORMAT.md) |
| Ediciones concurrentes y resolución | [SYNC_CONFLICTS](SYNC_CONFLICTS.md) |
| Claves de época, distribución y recuperación | [EPOCH_PROTOCOL](EPOCH_PROTOCOL.md) |
| Archivos manuales y mensajes | [SYNC_PACKAGE_FORMAT](SYNC_PACKAGE_FORMAT.md) |
| Amenazas y criterios | [NETWORK_THREAT_MODEL](NETWORK_THREAT_MODEL.md), [NETWORK_TEST_PLAN](NETWORK_TEST_PLAN.md) |

## Codificación y criptografía comunes

Todas las estructuras son arrays CBOR exactos y ordenados. `C(x)` es CBOR determinista del núcleo de RFC 8949 §4.2.1, con enteros y longitudes de mínima codificación. Cadenas y arrays de longitud definida. Solo enteros no negativos (la anchura indicada es un máximo, no anchura fija en cable), bytes `bN` de longitud N exacta, texto UTF-8 válido `t`, arrays, booleanos y null. Rechazar mapas, etiquetas, flotantes, negativos, UTF-8 inválido, tipos/versiones/valores reservados desconocidos, aridad incorrecta, bytes posteriores y codificación no canónica. Validar entradas firmadas/cifradas antes de usar. Los conjuntos van en orden lexicográfico estricto de bytes sin signo de la clave indicada. Preservar los bytes del texto, en especial el usuario exacto v1. Límites en KiB/MiB binarios. `H(x)` es SHA-256, `Z` son 32 bytes cero y nunca un ID real, `D(x)` es ASCII exacto `autarke/m6/` + etiqueta `x` + NUL. `||` concatena.

Objeto firmado `S(k,B)=C([1,k,C(B),sig])`, donde `C(B)` es un bstr y `sig=Ed25519.Sign(sk,D("signed")||C([1,k,C(B)]))`. ID `H(S)` de todos los bytes canónicos. Tipos 1 certificado, 2 estado de autoridad, 3 evento, 4 envoltura de época, 5 compañero de recuperación, 6 paquete manual. Rechazar claves/firmas Ed25519 inválidas o no canónicas y X25519 inválido o de bajo orden con bibliotecas revisadas. Verificar autoridad, función y destinatario además de la firma. Tipo, versión de trama o ALPN incompatibles cierran el intercambio. Sin negociación de versiones inferiores.

TLS 1.3, ALPN ASCII `autarke-m6/1`, autenticación mutua completa, sin datos tempranos, PSK ni reanudación. HPKE Base suite 0x0020/0x0001/0x0003, encapsulación nueva por envoltura y destinatario separado. El remitente se autentica mediante firma o canal vinculado, dado que HPKE Base no lo autentica. Eventos/snapshots usan ChaCha20-Poly1305 y HKDF-SHA256 con contextos separados. [TLS 1.3](https://www.rfc-editor.org/rfc/rfc9846.html) · [Vinculación TLS](https://www.rfc-editor.org/rfc/rfc9266.html) · [CBOR](https://www.rfc-editor.org/rfc/rfc8949.html) · [HPKE](https://www.rfc-editor.org/rfc/rfc9180.html) · [Ed25519](https://www.rfc-editor.org/rfc/rfc8032.html)

## Transporte y plataforma

| Plataforma | Wi-Fi Apple directo | TCP local Wi-Fi/Ethernet | Archivos |
| --- | --- | --- | --- |
| macOS, objetivo inicial | Network.framework con pruebas de interfaz y captura en dos dispositivos | Network.framework o sockets ligados; permisos cliente/servidor en futura compilación Network | Selector del sistema, AirDrop opcional externo |
| iOS/iPadOS, futuro | Candidato en primer plano; comprobar permisos y ejecución en segundo plano | Candidato, privacidad de red local y ciclo del sistema | Candidato mediante selector y AirDrop opcional |
| Linux/Windows, futuro | Transporte Apple indisponible | Candidato con interfaz, cortafuegos y ruta comprobados | Candidato, mismos bytes |
| Android, futuro | Transporte Apple indisponible; BLE diferido en todas las plataformas | Candidato si se verifican permisos, sockets y ciclo del sistema | Candidato si se verifican acceso, custodia y límites |

`includePeerToPeer` admite candidatos P2P. La ruta que se usa requiere evidencia. Apple documenta interfaces requeridas/prohibidas y advierte que la opción P2P del constructor moderno no surte efecto con interfaz específica requerida. Comprobar interfaz seleccionada, ruta, destino y cambios en dispositivos reales. Rechazar cuando no se pueda demostrar que es directo/en el enlace. Elegir LAN separadamente. Privacidad Local Network aplica a Bonjour y tráfico directo (macOS 15+, iOS/iPadOS 14+), revisar `NSLocalNetworkUsageDescription`, `NSBonjourServices` y permisos App Sandbox cliente/servidor únicamente para Network. [Apple TN3151](https://developer.apple.com/documentation/technotes/tn3151-choosing-the-right-networking-api) · [NWParameters](https://developer.apple.com/documentation/network/nwparameters) · [Constructor P2P](https://developer.apple.com/documentation/network/nwparametersprovider/peertopeerincluded%28_%3A%29) · [Apple TN3179](https://developer.apple.com/documentation/technotes/tn3179-understanding-local-network-privacy)

Ligar TCP a Wi-Fi/Ethernet autorizado o interfaz P2P comprobada por el sistema. Ruta en enlace sin gateway, solo IPv4 RFC1918 en enlace o IPv6 link-local con ámbito local. Rechazar destino TCP público, loopback, no especificado, broadcast, multicast o IPv4 mapeada; solo mDNS admite multicast local, con interfaz y saltos comprobados. Usar IP literal tras resolución local validada y sin DNS unicast de respaldo. Rechazar VPN, túneles, adaptadores virtuales, celular, proxy, relay y redirecciones. Cerrar ante cambios en interfaz, dirección, ruta o autorización. Si no se puede aplicar el límite, usar archivo manual explícito. AirDrop es entrega externa opcional sin garantía offline. Sin STUN/TURN, UPnP, DNS público, servicios alternativos externos, actualizaciones obligatorias o telemetría.

`Permiso y enlace → TLS mutuo → tramas acotadas → verificación → materialización transaccional`. Los archivos entran tras autenticar el paquete. Automática solo con la app desbloqueada, permisos del sistema, estado autorizado y pares reconocidos. Manual inicia una sesión explícita o usa archivos. Aislada detiene sockets y vacía estado transitorio. La compilación Offline conserva M0–M5 e impone aislamiento sin permisos de red. Una preferencia de Network y la ausencia de permisos son límites distintos. Bloqueo, reposo, cambio de ruta o transición de autoridad cierran sesiones antiguas y descartan resultados tardíos. Sin daemon. La apertura de archivos de sincronización en una futura compilación Offline requiere revisión separada.

### Permisos del sistema y de los modos

| Compilación o modo | Conexiones y descubrimiento | Consentimiento y custodia |
| --- | --- | --- |
| macOS Offline | Sin permisos App Sandbox de cliente o servidor de red y sin subsistema de red | M0–M5 existentes, Data Protection Keychain y archivos seleccionados |
| Futura Network macOS, automática o sesión manual en vivo | Se proponen `com.apple.security.network.client`, `com.apple.security.network.server`, autorización Local Network cuando aplique y declaraciones Bonjour si se habilita | El propietario activa Network. Emparejamiento inicial y operaciones sensibles con confirmación explícita. Custodia local aprobada en Keychain |
| Futura Network aislada o sesión solo con archivos | Estas operaciones no abren sockets. La compilación Network puede conservar sus permisos del sistema | Solo archivos seleccionados. AirDrop se utiliza fuera de la aplicación |
| Futuro candidato iOS/iPadOS | Autorización Local Network, descripción de uso y declaraciones de servicios si usa Bonjour | Emparejamiento explícito y archivos seleccionados. Verificar custodia local antes de habilitar |
| Futuros candidatos de escritorio y Android | Verificar cortafuegos, permisos de red local y control de interfaz antes de habilitar | Selector del sistema y custodia local autenticada. Una capacidad ausente deshabilita su operación |

## Bibliotecas candidatas

rustls 0.23 con proveedor Ed25519 sobre flujo fiable, incluido TCP de Network.framework. Revisar exportador, firmas, custodia Apple y compatibilidad real antes de fijar. TLS nativo Apple solo sería alternativa si conserva pinning, mutualidad y exportador. Reutilizar HPKE, Ed25519, HKDF/SHA-256 y ChaCha20-Poly1305 de M5, revisar si hace falta dependencia directa. Evaluar minicbor para arrays exactos acotados y Python cbor2 con prevalidación estricta como oráculo. Verificar versiones, licencias y dependencias antes de adoptar. [Verificación mutua Rustls](https://docs.rs/rustls/latest/rustls/server/danger/trait.ClientCertVerifier.html) · [Exportador Rustls](https://docs.rs/rustls/latest/rustls/enum.Connection.html#method.export_keying_material) · [Identidad TLS local Apple](https://developer.apple.com/documentation/network/creating-an-identity-for-local-network-tls) · [minicbor](https://docs.rs/minicbor/latest/minicbor/) · [cbor2](https://cbor2.readthedocs.io/) · [Rust HPKE](https://docs.rs/hpke/0.13.0/hpke/)

## Autarké Knowledge

Cada función requiere explicación, procedimiento, excepciones, incidencias, recuperación, riesgos, preguntas frecuentes y fuentes/vocabulario para la base LLM, con equivalencia EN/ES. Web mantiene paquetes y descargas consolidados y el centauro oficial. Registrar Virgil como asistente documental independiente mediante prompts bilingües, con referencias a la versión documental y rechazo de solicitudes de secretos. Nunca enviar palabras, claves, contraseñas, registros privados o logs sensibles. Sin IA en la app. Sin cambios a website/ ni activos Knowledge reservados.

Prompt propuesto para Virgil en español, sujeto a revisión Web: «Responde a partir de la documentación versionada de Autarké. Cita versión y apartado, distingue comportamiento aprobado de propuestas e indica cuándo falta evidencia. Nunca pidas frase, clave, credencial ni exportación privada. Usa ejemplos ficticios cuando haga falta». [Versión inglesa](../../NETWORK_PROTOCOL.md#autarké-knowledge).
