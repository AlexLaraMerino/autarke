# Validación de cierre M5 · 14 de diciembre de 2026

**M5 sigue abierto.** Procesos firmados comprobaron la reparación de elementos atribuibles de Keychain tras una interrupción, la cancelación asistida y el reintento autorizado, con la bóveda anterior preservada. Las pruebas con imagen de disco cubrieron destino inexistente, denegado, lleno y desconectado. El [registro actualizado](M5_ACCEPTANCE.md) distingue interfaz firmada, terminaciones de proceso, pruebas automatizadas y condiciones pendientes.

---

# Actualización de aceptación M5 · 14 de diciembre de 2026

**M5 sigue abierto.** La QA firmada creó un respaldo completo y tres partes compatibles. Python independiente autenticó los dos tipos bajo denegación IP del proceso. Cuatro instalaciones firmadas distintas restauraron y reabrieron el archivo completo y cada pareja. M5 abrió una bóveda M4 firmada con dos registros, rechazó la frase de otra identidad y activó Soberanía con la correcta. La bóveda migrada reabrió con ambos registros. Ledger comprobó las tres políticas y un corte autorizado por la frase. El respaldo automático local publicó y su configuración sobrevivió al reinicio. La sonda firmada confirmó denegación IP, lectura protegida de la clave de firma, cancelación real e intención de exportación parcial duradera. Swift verificó rechazo al límite y recuperación de espacio autorizada por la frase. El [registro de aceptación](M5_ACCEPTANCE.md) detalla bloqueos, mediciones y evidencias. Los informes anteriores se conservan debajo.

---

# Informe experimental de M5 · 14 de diciembre de 2026

[English](../../MILESTONE_REPORT.md) · [Índice](README.md)

**Implementado y validado parcialmente. La aceptación experimental queda pendiente.** M5 añade respaldos soberanos, distribución fija 2 de 3 del cifrado y Ledger cifrado y firmado. La app QA firmada restauró un respaldo ficticio de Python en una instalación aislada vacía. La reapertura protegida y una exportación completa desde esa instalación siguen requiriendo que el propietario autentique en macOS.

## Especificaciones y recuperación

- [Formato de respaldo soberano y matriz de permisos](SOVEREIGN_BACKUP_FORMAT.md)
- [Formato de respaldo distribuido](DISTRIBUTED_BACKUP_FORMAT.md)
- [Formato de Ledger y continuidad](LEDGER_FORMAT.md)
- [Recuperación independiente en terminal y en macOS](SOVEREIGN_RECOVERY.md)
- [Vector público interoperable congelado](../../tests/vectors/sovereign-m5-v1.json) y [vector de suite RFC 9180](../../tests/vectors/hpke-autarke-base-x25519-chacha.json)
- [Captura simulada en español](../screenshots/m5-sovereignty-es.png) y [captura simulada en inglés](../screenshots/m5-sovereignty-en.png)

## Evidencia

| Entorno | Resultado |
| --- | --- |
| macOS real aprovisionado | Se compilaron y verificaron las firmas de M5 y M5 QA con el perfil de desarrollo. QA usó directorio de bóveda y servicio Keychain propios dentro del grupo autorizado. Los permisos efectivos incluyeron App Sandbox, acceso a archivos elegidos y marcadores limitados a la app. La aplicación verificó un respaldo ficticio de Python, mostró el resumen, aceptó la restauración explícita y abrió la bóveda recuperada. La exportación posterior solicitó acceso protegido a la clave de dispositivo. Al redactar el informe aún no se había observado una exportación completa ni una reapertura protegida satisfactoria. |
| Bloqueo IP real, pruebas sin autenticación física de Keychain | Pasó la sonda de bloqueo IP. Pasaron 17 pruebas unitarias Rust, 9 pruebas de interoperabilidad Python y las pruebas nativas Swift de archivos y FFI. Pasaron los vectores oficiales HKDF, Ed25519 y HPKE. Fallaron los intentos de descifrar ambos tipos de artefacto con las claves operativas, la clave de firma o las claves públicas como entradas X25519. Ambos motores verificaron el vector congelado. A+B, A+C y B+C reconstruyeron exactamente los mismos bytes en ambos motores, con coherencia de las tres partes y recuperación autenticada. Se ejercitaron frase incorrecta, contenedor malformado, fragmentos alterados, repetidos, mezclados y truncados, versiones e índices inválidos, y alteraciones del orden y truncamiento de la cadena con referencia conocida. |
| Datos ficticios independientes y sondas nativas | Un estado más completo incluyó registros convencionales y deterministas, notas, favoritos, papelera, dos revisiones anteriores, Unicode exacto, comparación de contraseñas con M3 e historial. El alta de instalación generó una clave pública de firma distinta. Swift ejercitó lectura v1, confirmación v2, interrupciones antes y después del renombrado atómico y exportación sin sobrescritura. El archivo completo y cada pareja se restauraron en directorios vacíos distintos con claves públicas de dispositivo diferentes, usando material ficticio inyectado y sin autenticación física de Keychain. |
| Terminal independiente | Pruebas con seudoterminal real bajo bloqueo IP, respaldo íntegro en español y dos partes en inglés. La frase quedó oculta y el texto claro apareció solo al pedirlo explícitamente. Se rechazaron entrada redirigida y argumentos desconocidos sin reproducir sus valores. |
| Estructura de tamaño máximo | Rust divide y reconstruye los bytes exactos de un contenedor sintético de tamaño máximo y rechaza bytes ausentes o adicionales. La medición local offline duró unos 14 s y usó unos 929 MiB de RSS máxima del proceso Python/FFI, incluidas dos divisiones, copias del proceso anfitrión y reconstrucción. Se comprobó la estructura. Queda por medir la interpolación íntegra en Python y la recuperación firmada en macOS al máximo. |
| Regresión M1–M4 | M2 pasó 4.875 casos por implementación. M3 pasó 27 vectores congelados, entradas negativas y comprobaciones locales de recuperación y CSP en Chromium y WebKit. Pasaron las suites nativas y offline de M4. El control de Keychain sin firma devolvió -34018 como estaba previsto. El registro histórico mantiene la evidencia de aceptación real de M4. |

## Inventario

| Creado | Finalidad |
| --- | --- |
| `core/src/sovereign.rs`, `reference/python/sovereign.py`, `reference/python/requirements-m5.txt` | Implementaciones criptográficas independientes y entorno Python fijado |
| `sovereign_recovery_cli.py` | Terminal bilingüe con entrada oculta y visualización explícita del texto claro |
| `apps/macos/Sources/Sovereignty.swift`, `apps/macos/Sources/SovereigntyView.swift` | Puente Swift, operaciones de archivo e interfaz Soberanía |
| `tools/test_sovereignty.py`, `tests/offline_sovereignty.py`, `tests/test_sovereign.py`, `apps/macos/Tests/SovereigntyTests.swift` | Orquestación offline, validación cruzada y sondas nativas de M5 |
| `tests/vectors/hpke-autarke-base-x25519-chacha.json`, `tests/vectors/sovereign-m5-v1.json` | Vectores públicos de suite e interoperabilidad |
| Cuatro documentos de formato y recuperación en ambos idiomas y dos capturas etiquetadas | Formatos, permisos, procedimiento y evidencia visual |

Se actualizaron los manifiestos de Rust, el fichero de bloqueo, el registro de la característica y el puente de ejecución. Se integraron estado, almacenamiento, modelo, interfaz, Keychain y capturas Swift. Se actualizaron las herramientas de compilación y capturas y los documentos bilingües de especificación, arquitectura, decisiones, seguridad, riesgos, amenazas, hoja de ruta, pruebas, README, compilación, informe y dependencias. La compilación macOS predeterminada sigue seleccionando M4. El protocolo M1–M4, los vectores aprobados y las herramientas HTML y terminal de M3 mantienen sus formatos. Las licencias constan en [Avisos de terceros](THIRD_PARTY_NOTICES.md).

## Aceptación pendiente y riesgos

- Un ejemplo de documentación generado por gf256 para Shamir usa una importación de módulo inválida y no compila con rustdoc. Pasaron los otros 23 ejemplos y las pruebas unitarias Rust de M5.

- Terminar la comprobación real firmada de Keychain en M5, incluidas actualización de identidad, reapertura protegida, exportaciones entera y distribuida, cancelación y bloqueo, exportación programada y almacenamiento externo. Verificar los archivos de forma independiente y recuperar cada pareja en una instalación firmada vacía distinta.
- Ejercitar fallos en distintos puntos de importación, alta de clave de dispositivo, interrupción de compactación, cancelación de operaciones soberanas, publicaciones concurrentes y exportación parcial. Las pruebas previas a la sustitución y contra sobrescritura cubren parte del recorrido. Si el proceso termina entre Keychain y la confirmación local, puede quedar un elemento protegido que requiera reparación explícita. Una exportación a varios destinos puede dejar archivos parciales y cuenta con una intención local autenticada para resolver el resultado con Ledger habilitado. Un sistema de archivos que rechace la sincronización completa o el renombrado exclusivo puede impedir la exportación.
- Completar la prueba real de permisos y memoria transitoria. Swift y Python pueden retener copias temporales. Un atacante con acceso al sistema de archivos puede revertir o eliminar artefactos cifrados. Un respaldo antiguo auténtico puede omitir cambios recientes. La actualidad de respaldos e historial requiere una referencia externa de confianza.
- La retención de Ledger está sujeta al límite del archivo local y al de eventos. La política limitada exige autorización explícita con la frase para compactar. La exportación automática se ejecuta con la app abierta y autorizada. Quedan pendientes las mediciones de Python al máximo y un ciclo completo firmado de exportación y restauración offline.
- Rust y Python ofrecen los dos motores de recuperación. La API de navegador de M3 admite sus primitivas individuales, pero para M5 hace falta revisar el empaquetado local de HPKE, Ed25519, Shamir y validación estricta, y probar su interoperabilidad offline. La recuperación soberana en navegador queda diferida.

Antes de M6, completar los casos pendientes de M5, en particular recuperación en varias instalaciones y reparación de fallos de Keychain. En el diseño independiente de M6, definir cómo se obtendrá una cabecera de confianza y cómo se tratarán revocación, estados antiguos e interrupciones.

---

# Informe final — cierre experimental M4

[English](../../MILESTONE_REPORT.md) · [Índice](README.md)

**2026-12-13 — M4 aceptado experimentalmente en el Mac registrado.** Validación real realizada el 2026-12-11 y 2026-12-13. Se cierra la lista local autorizada, solo con identidades/credenciales ficticias. No autoriza secretos reales, publicación ni M5.

## Resultado

Aplicación nativa firmada como desarrollador completó creación/restauración, gestión determinista/convencional, cerrar/abrir/autenticar y recuperar correctamente el estado cifrado. Superados contraseña del Mac/Touch ID, cancelación, reparación de clave ausente, frase errónea, bloqueo manual/inactividad/pantalla/suspensión, purga y eliminación. Cancelación aparte de reautenticación de eliminar devolvió -128 y conservó archivo exacto/ambas claves protegidas. [Registro](M4_ACCEPTANCE.md) distingue acciones físicas/VoiceOver del propietario y evidencia directa de APIs/archivos.

-34018 resuelto en aplicación firmada con perfil correcto; sigue siendo control negativo esperado del ejecutable sin permisos. Sin rebajar Keychain: Data Protection, WhenUnlockedThisDeviceOnly, userPresence y synchronizable=false conservados al crear. Permisos efectivos: App Sandbox, identificadores correctos y único grupo Keychain autorizado; sin permisos de red/depuración.

## Archivos y decisiones

| Creados para cierre real | Función |
| --- | --- |
| `apps/macos/Tests/KeychainAcceptance.swift` | Comprobador separado del sistema real: atributos/denegación sin interacción, red, acceso protegido, archivos propios y caso acotado de clave ficticia ausente; sin claves/estado claro como salida |
| `tools/build_keychain_acceptance.py` | Firma comprobador con perfil/permisos efectivos de producción; sin mock ni firma débil alternativa |
| `M4_ACCEPTANCE.md`, `docs/es/M4_ACCEPTANCE.md` | Evidencia real/simulada/asistida y límites detallados |
| artefactos excluidos `build/acceptance/` | Logs de firma/pruebas, oráculo independiente ficticio y captura QA cifrada previa a limpieza |

Modificados: `tools/build_macos.py` valida vigencia/plataforma/UDID de aprovisionamiento, pertenencia del certificado elegido, equipo, App ID y grupo. `KeychainStore.swift` localiza perfil en Contents y sustituye igualdad no soportada de ACL por atributos públicos/lectura protegida. `Views.swift` añade etiquetas accesibles bilingües. Mensajes nativos/offline separan control negativo sin permisos de aceptación firmada. Actualizados nueve pares solicitados, compilación/aceptación e informes; históricos M1–M3 se conservan íntegros debajo del informe M4 anterior.

ABI C pequeña sigue siendo frontera Swift/Rust, con trazas excluidas de producción. Sin base de datos, eventos genéricos, servidor IPC, almacén débil ni componentes M5. Sigue faltando centauro original; se mantienen nombre/tipografías del sistema. Dominio oficial autarkeproject.org, adquisición registrada 2026-12-10.

## Resultados de pruebas

- **Sistema/interfaz reales:** certificado/perfil/dispositivo/firma/permisos, acceso protegido/reapertura, contraseña/Touch ID, denegación/cancelación, frase incorrecta/correcta y reparación, revisión/historial confirmados, generador/cancelación, favoritos/papelera/restauración/purga y eliminación autenticada. Pantalla/suspensión observadas bloqueadas a unos 40 segundos, antes de 300. Valores restaurados; Tab/etiquetas EN/ES comprobados y propietario confirmó revisión limitada VoiceOver en español.
- **Regresión automática:** 14 Rust, 4875 casos exactos Rust/Python cada uno, 27 fijos +128 derivaciones entre tres lenguajes, 102 inválidos JS/1024 muestreos, ocho de recuperación, suites Chromium/WebKit reales de archivo/CSP/portapapeles, 41 comprobaciones nativas, siete pruebas independientes de bóveda y quince de referencia. Repetidas pertinentes nativas/offline tras corrección. Sin modificar expectativas aprobadas.
- **Offline:** harnesses de IP denegada superados. Comprobador firmado con mismos permisos acredita EPERM/EACCES IPv4/IPv6 y después obtiene claves protegidas/abre archivo real en mismo proceso. Python con IP denegada descifra archivo real y coincide con UI/Rust/JavaScript. Alcance de proceso, no desconexión de todo el sistema.
- **Simulaciones explícitas:** fallos de adición/limpieza Keychain, escrituras/RNG inyectados, modelo con claves aportadas y límites sintéticos del flujo/contador. Archivos/bloqueo/permisos y portapapeles usan APIs reales; modelo no sustituye autenticación firmada.

Herramientas: macOS 27.0.1 arm64, Xcode 27.2 / Swift 6.4.2 (modo Swift 5), Rust 1.100.1, Python 3.14.7 / cryptography 51.0.1. Recuperación con Chromium 158.0.8127.108 y Playwright WebKit 26.0. Persisten prueba histórica limitada Safari 27.0.1 y fallo de arranque Firefox 146.0.1; sin nueva certificación Safari nativa.

SHA-256 intactos: HTML `d263e8a63b5e32e66b47b7fe8675c6021acec281afd59c0097fd40579cf03260`; vectores `ce69a9c351093a3337f7184ecf984c0ee11abd6ca987f2cfb7c83b88384a6db3`.

## Problemas resueltos y límites

Perfil buscado erróneamente en Resources en vez de Contents. Objetos SecAccessControl persistidos/construidos no eran CFEqual pese a descripción coincidente y causaban -25293; política de creación intacta, sustituida comparación inválida por atributos públicos/control real del sistema. Python no pudo leer contenedor directamente; comprobador firmado con mismos permisos solo entregó bytes cifrados. Sandbox externo anidado produjo trap libsecinit antes de main; App Sandbox propio se conservó para prueba IP firmada. Aviso genérico antiguo tras interrupción no ejecutó contra sesión bloqueada; se descartó/reinició.

Limpieza de memoria de mejor esfuerzo entre Swift/COW/bibliotecas/sistema; sin garantías de borrado físico, canales laterales, claves simétricas inextraíbles ni Secure Enclave directo. Logs/patrones acotados no cubren todos los artefactos. Historial del portapapeles, capturas, swap/fallos, rollback auténtico y transacciones entre almacenes siguen siendo riesgo. No acreditados corte físico, reinicio de macOS, versiones anteriores/Intel, modales/accesibilidad exhaustivos ni auditoría independiente. Frase sola no recupera convencionales/notas/parámetros desconocidos; sin respaldo soberano completo.

Pendientes licencia/distribución pública y recurso de marca original. Antes de autorizar aparte M5, revisar destinatarios/separación soberanos, formato portable exacto, recuperación frase+archivo y retención/rollback/borrado. Sin iniciar M5.

## Estado de entrega e instrucciones

[Compilar/ejecutar y lista completada](MACOS_BUILD.md) incluye comandos exactos. Bundle `build/macos/Autarke.app`, firmado localmente y con sandbox. Identidad/registros ficticios originales eliminados con aprobación; se conserva identidad pública ficticia vacía **bloqueada** tras cancelar eliminación aparte. Ajustes reales: español/sistema/300 segundos inactividad/30 portapapeles; Python confirmó cero credenciales. No convertir esta identidad conocida en uso real. Captura QA cifrada solo en build/acceptance excluido.

[Capturas históricas](../screenshots/m4-credentials-es.png) son ficticias rotuladas, no prueba de autenticación. Aceptación firmada real documentada aparte. Sin exportar claves privadas, pedir credenciales Apple, commits, publicación, notarización, distribución ni despliegues externos.

---

## Informes históricos — conservados, no estado actual

El informe M4 siguiente es de 2026-12-10; el aplazamiento Keychain queda sustituido por este cierre. Sus informes históricos M1–M3 se conservan.

# Informe del hito — M4 Bóveda y aplicación macOS

[English](../../MILESTONE_REPORT.md) · [Índice](README.md)

2026-12-10 · Experimental, sin publicar · Solo datos públicos ficticios

## Resultado y aceptación

M4 dispone de aplicación nativa SwiftUI compilable enlazada directamente con Rust, bóveda local cifrada, gestión de credenciales deterministas/convencionales e interfaz bilingüe. Se conserva compatibilidad con derivación v1, los 27 vectores aprobados y recuperación independiente.

**M4 no se considera experimentalmente aceptado como completado.** Falta verificar el ciclo real crear/restaurar → cerrar → abrir → autenticar con el sistema → recuperar estado. Una prueba real del Data Protection Keychain devolvió `errSecMissingEntitlement` (-34018). Los perfiles locales disponibles son iOS, no macOS para esta aplicación. El propietario ha elegido expresamente dejar pendiente esa verificación. No se introdujo Keychain antiguo ni control más débil. La vista previa ad hoc rechaza incorporación/desbloqueo protegidos. Pruebas simuladas y capturas no sustituyen este criterio de aceptación.

Sin secretos reales, commits, publicación, despliegues ni funciones M5. Es evidencia local de implementación/pruebas, no auditoría independiente ni versión de producción.

## Funcionalidades implementadas

- Identidad BIP39 aleatoria CSPRNG de 24 palabras, de solo lectura y confirmación de palabras 1/12/24; restauración validada, autenticación de bóveda existente antes de reparar custodia, autorización de bóveda vacía y limpieza parcial sin sobrescribir archivos previos.
- Keychain nativo Data Protection solicita no sincronizable, WhenUnlockedThisDeviceOnly/userPresence y solo Password/Vault keys. LocalAuthentication se vincula a recuperar claves; eliminar identidad usa contexto nuevo. Pendiente comportamiento real del sistema.
- Archivo estricto versionado AES-256-GCM con cabecera autenticada, HKDF-SHA256 completo por escritura, salt de 32 bytes/nonce de 12 nuevos, JSON UTF-8 acotado, directorio 0700/bóveda 0600, temporales solo cifrados, fsync/F_FULLFSYNC, rename atómico, flock y comparación contra escritura obsoleta.
- Credenciales deterministas/convencionales, búsqueda local, notas, favoritos, parámetros exactos, edición descriptiva, renovación preparada/confirmada, parámetros anteriores cifrados, papelera reversible y purga confirmada. Generador convencional 8..128, inicial 24/todos los grupos, muestreo por rechazo y composición obligatoria.
- Bloqueo manual/modelo, observadores de suspensión/pantalla, inactividad 300 segundos, portapapeles 30 segundos si sigue siendo propio, intervalos configurables, invalidación asíncrona, mostrar/ocultar/copiar y EN/ES con apariencia sistema/clara/oscura. Pendiente suspensión/pantalla reales.
- Solo nombre y tipografías del sistema: falta original del centauro aprobado y no se redibujó. Dominio oficial `autarkeproject.org`, adquirido 2026-12-10; sin web desplegada.

## Archivos creados y modificados

| Creados | Función |
| --- | --- |
| `core/src/runtime.rs` | ABI C sin trazas, derivación operativa, validación/cifrado de bóveda y generación aleatoria |
| `apps/macos/Bridge/autarke.h` | Contrato de dos funciones con entradas/resultados acotados y propiedad explícita |
| `apps/macos/Sources/{AutarkeApp,Views,Models,AppModel,CryptoBridge,KeychainStore,VaultStore,IdentityTransactions}.swift` | Aplicación, estado, sistema operativo y transacciones |
| `apps/macos/Tests/{NativeTests,UICapture}.swift` | Pruebas nativas y representación ficticia separada/rotulada |
| `tests/test_vault.py`, `tests/offline_native.py` | Comprobaciones Python/FFI independientes y prueba obligatoria de IP denegada |
| `tools/{build_macos,test_macos,capture_macos}.py` | Compilación/firma offline, pruebas y capturas |
| `VAULT_FORMAT.md`, `docs/es/VAULT_FORMAT.md` | Bytes/esquema/ciclo exactos especificados antes de implementar |
| `MACOS_BUILD.md`, `docs/es/MACOS_BUILD.md` | Compilar/ejecutar y lista real aplazada |
| `docs/screenshots/m4-{onboarding-es,credentials-es,settings-en-light}.png` | Vistas SwiftUI reales con sesiones ficticias y claves aportadas rotuladas |

Modificados: `core/Cargo.toml`/`Cargo.lock` añaden dependencias opcionales consolidadas AES-GCM/aleatoriedad/limpieza/serde-derive y bibliotecas estática/dinámica; `core/src/lib.rs` y `main.rs` excluyen trazas del objetivo de ejecución. `.gitignore` excluye `/build/`. Actualizados los nueve pares documentales solicitados, informes y avisos de terceros. Se conserva abajo evidencia histórica M1–M3. No se reescribieron expectativas aprobadas.

Resultado local: `build/macos/Autarke.app` es vista previa sandbox con firma ad hoc, no versión funcional aprovisionada. Ejecutables de prueba y representación ficticia separados en `build/tests/`, excluidos del control de versiones.

## Resultados

| Comprobación | Resultado y alcance |
| --- | --- |
| Rust | 14 pruebas superadas: 8 históricas +6 de ejecución; 27 vectores/claves operativas, contenedores inválidos/corruptos/truncados, clave incorrecta, fallo RNG inyectado, grupos y esquema |
| Interoperabilidad de bóveda independiente | 7 pruebas Python/FFI superadas: Python HKDF/AESGCM descifra archivos Rust y Rust descifra archivos Python independientes; corrupción byte a byte, esquema malformado autenticado, límites/null ABI y máscaras |
| Sistema de archivos/FFI/estado nativos | 41 comprobaciones superadas: permisos/aleatoriedad fresca, bloqueo real entre procesos, escrituras obsoletas, interrupción/commit incierto, rechazo symlink/FIFO, Unicode exacto, edición, parámetros preparados, papelera/restauración, reapertura con claves aportadas, cancelación y temporizadores/sustitución del portapapeles |
| Keychain simulado | Pruebas rotuladas de adición/limpieza parcial y reparación por ausencia superadas; no acreditan autenticación del sistema |
| Offline M4 | Loopback IP numérico denegado EPERM/EACCES antes de superar pruebas nativas, 7 de bóveda y 15 Python de referencia con IP bloqueada por macOS; IPC Unix permitido. Uso autenticado real offline pendiente. |
| Regresión M1/M2 | 4875 casos exactos Rust/Python por implementación superados de nuevo con IP denegada |
| Regresión M3 | 27 fijos +128 derivaciones entre tres lenguajes, 102 inválidos JS, 1024 casos de muestreo, 8 pruebas Python de recuperación y suites locales Chromium/WebKit de interfaz/CSP/portapapeles superadas con IP denegada |
| Compilación/interfaz | Vista previa compila/firma localmente; tres capturas ficticias revisadas en español oscuro e inglés claro. Corregido contraste de textos/iconos/selección lateral. Pendiente aceptación completa teclado/VoiceOver. |
| Keychain/autenticación/sesión reales | **Pendiente por elección del propietario**, prueba -34018. Sin afirmar Touch ID/alternativa, cancelación, ACL persistida, no sincronización/solo dispositivo, reapertura firmada, suspensión/pantalla o eliminación autenticada de identidad |

Herramientas: Xcode 27.2 / Swift 6.4.2, Rust 1.100.1, Python 3.14.7 / cryptography 51.0.1 y macOS arm64. Regresión con Chromium 158.0.8127.108 y Playwright WebKit 26.0. Resultado limitado anterior Safari 27.0.1 conservado como histórico; no se repitió Safari nativo en M4. Firefox 146.0.1 conserva limitación documentada de arranque.

SHA-256 intactos: HTML `d263e8a63b5e32e66b47b7fe8675c6021acec281afd59c0097fd40579cf03260`; vectores `ce69a9c351093a3337f7184ecf984c0ee11abd6ca987f2cfb7c83b88384a6db3`.

También pasó una prueba manual limitada de la vista previa ad hoc real: incorporación EN/ES, frase generada enmascarada de solo lectura y confirmaciones, avance con Tab entre campos, cancelar/limpiar, reabrir vista previa y Comando-Mayúsculas-L descartando/limpiando introducción de restauración. No se creó identidad ni se deduce autenticación Keychain. Idioma de menús/diálogos nativos depende del sistema; textos propios y comando de bloqueo siguen el idioma de la aplicación. Pendiente aceptación completa de teclado/VoiceOver.

## Hallazgos y decisiones

ABI C pequeña frente a UniFFI para siete operaciones concretas, evitando dependencias de generación/ejecución. Entradas prestadas/acotadas; salida con propietario/liberación y limpieza explícitos, comprobaciones null/error y contención de unwind. Sin criptografía duplicada Swift ni puente de procesos/HTTP. `--no-default-features --features runtime --lib` excluye diagnósticos; solo deriva dos sectores operativos. Propiedad manual requiere revisión de seguridad.

Swift String considera iguales formas Unicode canónicamente equivalentes. v1 exige bytes exactos: Derivation y estado de texto SwiftUI comparan UTF-8, y una regresión verifica contraseñas distintas. Candidatas de renovación comprueban solicitud/campos para rechazar resultados obsoletos; bloquear renueva tokens para permitir sesión posterior. Se abren archivos no regulares sin bloquear antes de comprobar tipo, evitando esperas en FIFO. Un resultado tras rename sin confirmar persistencia se declara incierto, no archivo intacto. Capturas repetidas usan ventana AppKit explícita separada para que restauración de ventanas no oculte resultados.

## Limitaciones, decisiones pendientes y preparación M5

Seguir [instrucciones y lista aplazada](MACOS_BUILD.md). Aportar perfil macOS compatible e identidad de firma antes de intentar aceptación real; no se operaron cuentas externas. La igualdad estricta de ACL persistidas puede requerir investigar el sistema aprovisionado. Comparar objetos construidos no lo acredita.

Limpiar buffers no garantiza borrado físico en cadenas/Data/COW Swift, bibliotecas Rust, swap, snapshots de fallos o gestores del portapapeles. Tras autorizar, claves son legibles por el proceso; no se afirman inextraíbles ni guardadas directamente en Secure Enclave. Revisión de código/búsqueda en cifrados ficticios no detectó persistencia propia de frase/contraseña determinista ni logs de secretos; no demuestra ausencia en todos los artefactos del sistema. Pendientes cortes físicos de energía, macOS anteriores/Intel, accesibilidad completa y ciclo real protegido. Inyección de fallos software/RNG se declara simulada.

GCM no detecta rollback auténtico. Claves/archivo no forman transacción atómica única y pueden requerir frase para reparar. Purgar no elimina copias antiguas. Frase sola no recupera contraseñas convencionales, notas ni metadatos desconocidos. Sin respaldos/historial soberanos, emparejamiento, sincronización, red, wallet ni funciones M5+.

Ahora: mantener aceptación experimental abierta y compatibilidad de recuperación. Antes de autorizar M5: revisar destinatarios/separación soberanos, formato portable exacto, recuperación completa frase+archivo, retención convencional y rollback/borrado. Mantener abiertos P-05, P-07 licencias/distribución, símbolo original ausente y revisión independiente. No se autoriza usar secretos reales ni publicar.

## Capturas — interfaz ficticia

![Incorporación inicial en español — simulada](../screenshots/m4-onboarding-es.png)

![Credenciales en español — simuladas](../screenshots/m4-credentials-es.png)

![Ajustes claros en inglés — simulados](../screenshots/m4-settings-en-light.png)

---

# Informe del hito — M3 Recovery

[English](../../MILESTONE_REPORT.md) · [Índice](README.md)

Fecha: 2026-12-10 · Experimento no publicado; solo semillas públicas ficticias

## Resultado y alcance

Tras la aceptación provisional de M1/M2, M3 incorpora `recovery.html` autónomo bilingüe con implementación JavaScript/Web Crypto independiente y terminal Python interactiva separada sin trazas. No cambia la derivación. Se implementa recuperación local individual; no bóveda, sincronización, historial, aplicación nativa, generación aleatoria ni publicación. Es evidencia local, no revisión independiente ni autorización para secretos reales.

## Archivos creados

| Archivos | Propósito |
| --- | --- |
| `recovery.html`, `recovery.html.sha256` | Interfaz autónoma oscura inglés/español y checksum acompañante |
| `recovery_cli.py` | Entrada TTY bilingüe, frase/usuario ocultos y revelado explícito una vez |
| `recovery/cli_core.py` | Recuperación solo de contraseña sin trazas; reutiliza parseo Python |
| `recovery/engine.js` | Protocolo independiente con SHA-256, HKDF completo y HMAC Web Crypto |
| `recovery/ui.js`, `recovery/style.css`, `recovery/layout.html` | Interfaz, estilos locales mínimos, traducciones y estructura |
| `tools/build_recovery.py` | Archivo determinista, diccionario/licencia incluidos y generación/comprobación de CSP y checksum |
| `tests/js_recovery.cjs` | Pruebas entre tres lenguajes, negativos y límites sintéticos |
| `tests/browser_recovery.cjs` | Pruebas reales de archivo local, interfaz, vectores, portapapeles, limpieza y CSP efectiva |
| `tests/test_recovery.py` | Ocho pruebas de recuperación/TTY/seguridad estática con subcasos |
| `tests/offline_recovery.py`, `tests/offline.sb` | Comprobación de bloqueo IP y suites offline; solo IPC Unix de navegador permitido |

## Documentación modificada

Actualizados los siete documentos solicitados en ambos idiomas: SPECIFICATION.md, ROADMAP.md, DECISIONS.md, SECURITY.md, RISKS.md, TESTING.md y MILESTONE_REPORT.md. Sincronizados README.md, ARCHITECTURE.md, THREAT_MODEL.md y THIRD_PARTY_NOTICES.md para retirar estados M3 obsoletos y documentar entradas, fronteras y atribución incluida. El informe previo M1/M2 se conserva abajo como evidencia histórica. No se modificaron vectores públicos ni código de referencia Rust/Python existentes.

## Resultados de interoperabilidad

- **27/27 vectores fijos:** JavaScript, Rust y Python coinciden en contraseña y parámetros. M3 no devuelve claves intermedias deliberadamente. El motor de terminal sin trazas también pasa los 27.
- **128 derivaciones adicionales:** coincidencia entre tres lenguajes con perfiles, puertos/www, usuarios Unicode/vacíos/máximos y revisiones extremas.
- **1024 casos sintéticos:** los 256 bytes en cuatro perfiles; además, rechazo de candidato completo, continuación de flujo, formato exacto, agotamiento y completar con último byte.
- **102 negativos JavaScript**, además de separadores/checksum/Unicode/cancelación e integridad del diccionario.
- **8 pruebas Python M3 con subcasos:** pseudoterminal real para mostrar en inglés y descartar en español, sin eco de frase/usuario, frase inválida sin traceback, rechazo de redirección/argumentos secretos, prohibición de rutas de trazas y comprobación estática del HTML/CSP.
- **4875 casos Rust/Python originales por implementación** superados otra vez con IP bloqueado. Las 15 pruebas Python de referencia también volvieron a pasar.

## Resultados de navegador y portapapeles

| Entorno | Resultado | Alcance |
| --- | --- | --- |
| Chromium / Google Chrome 158.0.8127.108, perfil temporal de pruebas | Superado | 27 vectores en file:// final; EN/ES, previsualización, ocultación, copiar/vaciar explícitamente, invalidación, rechazo de saltos, limpieza/temporizadores y anchura móvil |
| Playwright WebKit 26.0 | Superado | Misma suite completa local |
| Safari nativo 27.0.1 | Prueba manual limitada superada | Archivo final, vector público `root-0-standard-v1`, dominio canónico, vaciado de frase, contraseña esperada oculta/visible y limpieza |
| Playwright Firefox 146.0.1 | No pudo arrancar; sin verificar | Fallos de permiso de extensión sandbox y framebuffer SWGL, seguidos de timeout; no se deduce fallo de derivación |

Chromium y WebKit no registraron solicitudes remotas de la aplicación durante recuperación ordinaria. Las promesas de escritura de portapapeles se resolvieron y después se sobrescribió con texto vacío explícitamente. No se inspeccionó contenido anterior ni historial. La automatización completa Safari quedó desactivada; no se cambiaron sus preferencias ni perfiles del usuario. La prueba Safari nativa no utilizó bloqueo IP ni equivale a la suite WebKit completa. Hace falta un entorno Firefox operativo antes de anunciar compatibilidad.

## Resultados de CSP y funcionamiento offline

El HTML final tiene meta CSP que permite solo hashes SHA-256 exactos de script/estilo y deniega conexiones, recursos externos, objetos, marcos/workers, URL base y formularios. En Chromium y WebKit, los intentos reales de script/estilo no autorizado, imagen, fetch, base y formulario produjeron las violaciones esperadas. Alterar bytes del script sin cambiar hash deshabilitó recuperación. La aplicación autorizada continuó reproduciendo vectores. Meta no proporciona frame-ancestors ni se afirma autenticar el archivo.

**Suite M3 final superada con IP bloqueado por macOS.** Antes de ejecutar JS, adaptadores, TTY reales y navegadores, se exigió EPERM/EACCES en conexión a loopback numérico. La política permite sockets Unix para IPC de perfiles/procesos; IP, incluido TCP loopback, sigue denegado. Prohibir todos los sockets también pasó las pruebas sin navegador, pero impedía el singleton Unix de Chromium, justificando la excepción estrecha. El alcance son procesos probados, no todo el sistema ni servicios de fondo.

El HTML no necesita herramientas de compilación, servidor ni archivos vecinos al ejecutar. Preparar pruebas descargó Playwright/Firefox/WebKit a cachés locales. La terminal requiere paquetes Python y ayudantes/diccionario documentados. No se afirma compilación offline en equipo nuevo ni binario autónomo de terminal. Reproducción en [Pruebas](TESTING.md).

SHA-256 del HTML final: `d263e8a63b5e32e66b47b7fe8675c6021acec281afd59c0097fd40579cf03260`. El acompañante ayuda a comparar copias confiables; un atacante puede sustituir ambos archivos.

## Hallazgos de seguridad y límites restantes

- Campos de una línea pueden eliminar saltos pegados silenciosamente. Dominio, usuario y revisión utilizan áreas de texto con aspecto de una fila: los saltos llegan a validación y se rechazan. Normalizar CRLF a LF no cambia dominios/usuarios aceptados y conserva equivalencia de separadores de frase.
- Solo se deriva Password Key ordinariamente. JavaScript utiliza clave HMAC Web Crypto no exportable; no muestra PRK, otros sectores ni trazas. No exportable no protege frente a una página maliciosa que invoque la clave. La terminal no calcula trazas y oculta errores con datos de entrada.
- Limpiar/editar invalida resultados pendientes; frase vaciada al enviar, resultado oculto, ocultación a 30 segundos y limpieza al ocultar/salir/restaurar o tras dos minutos sin actividad. Se comprueba DOM/comportamiento visible, no borrado físico.
- Cadenas inmutables, CryptoKeys nativas, memoria de navegador/terminal/sistema, gestores del portapapeles, capturas, extensiones, métodos de entrada, swap, fallos y grabaciones siguen sin control garantizado. Frase visible al introducirla en HTML. Una contraseña revelada en terminal puede quedar en pantalla. Respuestas de terminal de una línea; vaciar entrada pendiente es solo mejor esfuerzo.
- CSP restringe el archivo, pero no autentica una sustitución completa. Hashes internos y checksum de la misma fuente no confiable no resuelven procedencia. Distribución/firma confiable, revisión independiente y licencias propias siguen pendientes.

## Dominio oficial y decisiones pendientes

Registrado documentalmente `autarkeproject.org` como dominio oficial, adquirido el **10 de diciembre de 2026**, según el propietario. No se realizaron acciones de registrador, DNS, hosting, correo, certificados ni publicación; no se inventó contacto de seguridad.

P-05–P-11 siguen abiertos: contenedores soberanos/conversiones asimétricas, persistencia/nonces/custodia, licencias/Apple, red/épocas, borrado, compatibilidad antigua y comunicación/revisión independiente. En M3 quedan pendientes Firefox y distribución/firma confiable. Solo se usaron datos ficticios. Sin inicializar repositorio, commits, publicación ni cambios de credenciales reales.

## Registro histórico M1/M2

El siguiente registro corresponde al estado M2, anterior a la autorización M3; sus ausencias y referencias futuras son históricas.

### Resultado

Las decisiones P-01–P-04 aprobadas por el propietario se han incorporado a una especificación de derivación byte a byte. La revisión local inicial no encontró contradicciones bloqueantes en HKDF, HMAC, perfiles o frase tras las aclaraciones gramaticales y de límites siguientes. Por ello comenzó M2: existen dos implementaciones escritas independientemente que reproducen la misma contraseña ficticia e intermedios offline. No es versión estable, auditoría independiente ni gestor para producción.

### Archivos modificados

Siete documentos fundacionales y sus equivalentes españoles: README.md, SPECIFICATION.md, DECISIONS.md, ROADMAP.md, ARCHITECTURE.md, SECURITY.md y THREAT_MODEL.md. Se conservaron los demás documentos. `.gitignore` añade `core/target/` a las exclusiones existentes de entornos locales.

### Archivos creados

| Ruta | Propósito |
| --- | --- |
| `core/Cargo.toml`, `core/Cargo.lock` | Paquete Rust, dependencias criptográficas y de formato fijadas; publicación desactivada |
| `core/src/lib.rs` | Derivación, normalización, validación, trazas públicas y pruebas unitarias Rust |
| `core/src/main.rs` | Adaptador JSON por línea con modo público explícito |
| `reference/python/autarke.py` | Referencia y adaptador Python independientes |
| `reference/python/english.txt` | Diccionario oficial inglés BIP39 incluido, checksum verificado al ejecutar |
| `reference/python/requirements.txt` | Versiones Python fijadas y probadas |
| `tests/build_vectors.py` | Generación explícita de datos ficticios, separada de la verificación ordinaria |
| `tests/test_reference.py` | Resultados conocidos y pruebas semánticas y de límites Python |
| `tests/verify.py` | Vectores fijos, cruce entre lenguajes, negativos y comprobación de bloqueo de red |
| `tests/vectors/derivation-v1.json` | 27 resultados públicos con todos los valores intermedios |
| `TESTING.md`, `docs/es/TESTING.md` | Preparación, contrato, procedencia de vectores y reproducción offline |
| `THIRD_PARTY_NOTICES.md`, `docs/es/THIRD_PARTY_NOTICES.md` | Atribución y permiso MIT del diccionario y metadatos de licencias |
| `MILESTONE_REPORT.md`, `docs/es/MILESTONE_REPORT.md` | Este informe bilingüe |

### Resultados de interoperabilidad

**Superados: 4875 casos por implementación**, comparando el JSON decodificado exacto. Incluyen 27 vectores fijos, 30 comprobaciones de normalización e idempotencia, 209 solicitudes inválidas o de límites, 4097 casos BIP39 de codificación/decodificación/separadores, 256 conversiones de entropía ficticia y 256 derivaciones completas del corpus determinista. Además, ambos adaptadores rechazan ejecutarse sin el indicador público explícito.

Cada comparación de derivación incluye parámetros canónicos, PRK, siete claves, prefijo, contador/mensaje/HMAC, posiciones rechazadas, candidatos completos, consumo y contraseña. Los vectores incluyen rechazos reales de composición Standard/Extended/Compatible y PIN con cero inicial. Python produjo expectativas fijas y Rust comprobó cada campo por separado. Resultados RFC/BIP39 conocidos y un formato de serialización especificado manualmente aportan anclas adicionales; el corpus no es un oráculo de auditoría externa.

### Resultados de límites y entradas inválidas

**Superadas: 8 pruebas unitarias Rust y 15 Python**, con subcasos. Cubren caso 1 RFC 5869, caso 1 HMAC RFC 4231, BIP39 cero/FF, los 256 bytes del muestreador por perfil, bytes UTF-8 frente a caracteres, todos los controles de usuario prohibidos, límites de hostname y puerto, serialización exacta, rechazo de candidato completo, continuidad y agotamiento. Se prueba el contador comenzando por el último, sin calcular 2^32 bloques. No se afirma probar exhaustivamente todos los flujos HMAC posibles.

### Resultados de funcionamiento offline

**Superado con bloqueo de red impuesto por el sistema en macOS arm64.** Primero se recibió EPERM al conectar a loopback numérico; después se ejecutaron ambas implementaciones y sus 4875 casos cruzados por cada una. `cargo test --offline --locked` y las pruebas Python también pasaron bajo esa política.

Entorno: Rust/Cargo 1.100.1, Python 3.14.7 y cryptography 51.0.1. Inicialmente faltaba Rust; se instaló con rustup oficial en `~/.cache/autarke-m2/` sin editar archivos de inicio de la terminal. Las dependencias Python están aisladas en `.venv/`, excluido del proyecto. Preparar usó descargas; ejecutar pruebas no. No se incluyen compiladores ni paquetes en el repositorio ni se garantiza compilación offline en un equipo nuevo o en otras plataformas. Comandos en [Pruebas](TESTING.md).

### Hallazgos y ambigüedades resueltas

- Las cadenas exactas de salt y contexto tienen 15 y 21 bytes. Sus bytes literales determinan la serialización; el prefijo del contexto es `00000015`.
- Los alfabetos tienen 72, 62 y 10 caracteres; los umbrales aprobados 216, 248 y 250 eliminan sesgo modular antes del rechazo de composición. Descartar candidatos no reinicia ni alinea el flujo.
- El parser utiliza gramática ASCII explícita, sin parsers URL/IDNA del sistema. Conservar 80/443 explícitos produce identidades distintas de puerto ausente. Canonicalizar puertos con ceros iniciales.
- Quitar www puede descubrir un literal IPv4 aplazado. Se rechaza esa elección y se conserva idempotencia; `www` local y `www.www` tienen comportamiento explícito.
- CR/LF, DEL, colas URL no ASCII, sintaxis Punycode, UTF-8 inválido y avisos Cf/espacios tienen reglas explícitas. Las versiones Unicode de avisos pueden diferir sin afectar contraseñas.
- Se puede completar con el último byte del bloque final; solo falla pedir otro byte. La revisión inicial 1 es independiente del contador inicial 0.
- La rotación sigue siendo un parámetro del llamador. No se añade estado de revisión activa ni se afirma cambiar la contraseña de un servicio externo.

### Decisiones pendientes y siguientes pasos

P-01–P-04 están aprobadas para derivación; conversiones asimétricas pendientes deliberadamente. P-05–P-11 siguen cubriendo contenedores soberanos, bóveda/nonces/custodia, licencias y Apple, red/épocas, borrado, compatibilidad antigua y comunicación/revisión independiente de seguridad. Todavía no hay LICENSE que conceda derechos sobre código propio; inspeccionar licencias de dependencias no cierra P-07.

Revisar aclaraciones gramaticales y vectores antes de preparar recuperación autónoma M3. M3 necesita entradas y salidas adecuadas para producción y procedencia verificable; los adaptadores actuales nunca deben recibir raíces reales. No se añadió bóveda, red, historial, GUI, wallet ni generador convencional de credenciales aleatorias. No se publicó repositorio, no se inicializó git ni se hicieron commits.
