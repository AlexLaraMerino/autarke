# Arquitectura

## Límite del diseño M6.1 · 15 de diciembre de 2026

Rige la aceptación M5. El flujo propuesto es transporte local → TLS mutuo → tramas acotadas → estado operativo autenticado. El archivo entra tras autenticar paquete y objetos. Control soberano y épocas, DAG operativo, Ledger y recuperación M5 tienen finalidades distintas. La transacción local propuesta vincula bóveda, DAG y Ledger según política. Conserva formatos portables. No se han añadido servicios, motor de almacenamiento ni permisos de red. [Diseño](NETWORK_PROTOCOL.md) · [Transacción local](SYNC_EVENT_FORMAT.md#commit-local).

## Material histórico

**Estado M4 — 2026-12-13:** aceptación experimental superada en el Mac registrado, solo datos ficticios. Véase [evidencia real/simulada](M4_ACCEPTANCE.md). Sin autorizar producción, publicación ni M5.

[English](../../ARCHITECTURE.md) · [Índice](README.md)

Estado: M4 aceptado experimentalmente · Actualizado: 2026-12-13

## Sistema actual y siguiente sistema mínimo

M1 tiene la derivación especificada y M2 ofrece biblioteca y adaptador experimental Rust y referencia Python independiente con vectores públicos: entrada → parámetros canónicos validados → derivación → salida. No comparten código del protocolo; ambas utilizan bibliotecas criptográficas consolidadas. Python usa HKDF de cryptography y HMAC/SHA-256 estándar; Rust usa HKDF/HMAC/SHA-256 de RustCrypto y bip39. M3 incorpora motor JavaScript/Web Crypto independiente incluido con interfaz, estilos y diccionario en recovery.html. La terminal Python comparte parseo/serialización con la referencia, pero calcula un flujo sin trazas solo para contraseña. Ninguna entrada ordinaria invoca adaptadores de trazas. No hay capa de servicios, base de datos, bus de eventos ni framework de plugins. Véanse [Pruebas](TESTING.md) para evidencia limitada y preparación de dependencias.

## Ciclo de claves propuesto

| Material | Propósito | Persistencia prevista |
| --- | --- | --- |
| Frase / entropía / PRK | Establecer raíz y derivar sectores | Solo transitorio; nunca transmitido entre dispositivos |
| Password Key | Derivar contraseñas deterministas | Almacenamiento operativo local protegido por el sistema |
| Vault Key | Cifrar bóveda local | Almacenamiento operativo local protegido por el sistema |
| Sync Key Material | Separar sincronización de otros sectores | Ciclo exacto pendiente; las épocas futuras serán aleatorias y no calculables desde una época comprometida |
| Discovery Key | Descubrimiento local privado | Protegida por el sistema si hace falta; exposición, vinculación y rotación pendientes |
| Authority Key Material | Derivar clave de certificación soberana | Material privado transitorio; puede persistir la clave pública verificadora |
| Backup Key Material | Destinatario de respaldos soberanos | Material privado transitorio; puede persistir la clave pública de cifrado |
| History Key Material | Destinatario de historial soberano | Material privado transitorio; puede persistir la clave pública de cifrado |
| Claves privadas de dispositivo | Firma y transporte de instalación | Protegidas por el sistema; generadas independientemente por instalación |

No están especificadas las conversiones de material sectorial a claves privadas asimétricas. No reutilizar claves Ed25519 como X25519 ni elegir conversiones improvisadas. Las subclaves de bóveda por dispositivo o su envoltura pueden justificarse después para evitar dominios de nonces compartidos; no se añaden ahora.

## Aplicación macOS de un dispositivo

Interfaz SwiftUI → frontera pequeña del motor Rust → bóveda local autenticada y almacén de claves del sistema. La interfaz distingue identidad de derivación, metadatos descriptivos y permiso de autocompletado. La biometría debe permitir acceso operativo sin pedir habitualmente la frase. Se propone un archivo local cifrado con sustitución atómica hasta que necesidades medidas justifiquen una base de datos.

Desbloquear expone datos de trabajo al proceso. Bloquear debe descartar claves transitorias y contraseñas derivadas cuando sea viable. Se implementan APIs concretas según se detalla abajo; controles Keychain reales, exclusión cloud y ciclo autenticado superados en el alcance registrado. Pruebas simuladas siguen separadas.

## Bóveda, historial, sincronización y respaldo son distintos

Bóveda: estado de trabajo actual, legible durante el uso ordinario. Historial: registro histórico privado, propuesto con cifrado a un destinatario público soberano, firmas de dispositivos autorizados y enlaces a registros anteriores. Un dispositivo puede añadir con material público sin conservar la clave soberana de lectura. [HPKE](https://www.rfc-editor.org/rfc/rfc9180.html) es un contenedor candidato; Base por sí solo no autentica al autor. Siguen siendo necesarias firmas y vinculación confiable de claves públicas.

La sincronización transfiere operaciones autorizadas; no es automáticamente un archivo soberano ni un respaldo. El respaldo es un artefacto portable de recuperación y debe restaurarse independientemente. Si los permisos difieren, hacen falta destinatarios y claves separados. El malware del mismo proceso puede seguir copiando texto claro o invocando claves disponibles.

El historial debe cubrir creación, edición, rotación, cambios de dominio o usuario, eliminación, exportación, autorización y revocación de dispositivos, con parámetros históricos necesarios. Excluir frases, contenido del portapapeles y contraseñas deterministas en claro. La eliminación frente al archivo de solo anexado requiere una política revisada de retención y destrucción de claves; no se promete historial inmutable.

## Integraciones futuras

Las extensiones no conservarán frase, Password Key ni Vault Key. Un canal local autenticado de Native Messaging solicitará una credencial concreta con autorización explícita de origen. Una equivalencia de derivación nunca concede permiso de autocompletado. No se justifica un servidor HTTP local ahora.

La migración mantiene dos identidades temporalmente y registra cambios manuales pendientes y completados en los servicios. Sin automatización web inicial. Clientes nativos iOS/Android y evaluación de Tauri para Windows/Linux seguirán a macOS. Red, Event Sourcing y DAG son diseños aplazados en [Red](NETWORK.md), no dependencias del primer hito.

## Arquitectura concreta M4 y frontera verificada

`apps/macos/Sources` contiene SwiftUI, AppModel/estado Codable, VaultStore, KeychainStore, IdentityTransactions y CryptoBridge. `core/src/runtime.rs` valida/cifra/genera mediante siete operaciones C acotadas. Flujo: interfaz → Rust dentro del proceso → Keychain/archivo atómico nativos → interfaz. Un cifrado y dos cuentas Keychain cubren un dispositivo; sin capa de servicios, base de datos, red ni eventos genéricos.

KeyCustodian es interfaz mínima para fallos parciales de prueba; producción siempre crea KeychainStore real. Sin backend simulado seleccionable. Inyección ficticia TESTING/aplicación de capturas excluidas de Autarke.app. Comprobador separado/firmado usa servicios reales y mismos entitlements efectivos; no entrega claves ni estado claro.

Cancelación/generación protegen resultados en segundo plano; bloquear descarta estado, claves y contextos. Solo preferencias fuera del cifrado. Parámetros anteriores operativos dentro; historial soberano sin lectura/respaldo portable siguen en M5. [Formato exacto](VAULT_FORMAT.md), [compilación](MACOS_BUILD.md), [evidencia real](M4_ACCEPTANCE.md).

## Soberanía en M5

Swift gestiona la autenticación del sistema, la selección de archivos y las transacciones. La característica soberana de Rust concentra la criptografía portable y valida la bóveda local v2. Python implementa de forma independiente la verificación y recuperación portables. Los cambios de credenciales comparten una confirmación local atómica con los eventos obligatorios de Ledger. Una exportación externa registra una intención local duradera, publica y finaliza. Si la publicación afecta a varios archivos, concilia con los resúmenes guardados o autoriza una interrupción con la frase. [Transacciones y formato](SOVEREIGN_BACKUP_FORMAT.md).
