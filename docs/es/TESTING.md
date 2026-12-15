# Pruebas M1/M2/M3

**Estado M4 — 2026-12-13:** aceptación experimental superada en el Mac registrado, solo datos ficticios. Véase [evidencia real/simulada](M4_ACCEPTANCE.md). Sin autorizar producción, publicación ni M5.

[English](../../TESTING.md) · [Índice](README.md)

Estado: experimental, solo datos públicos ficticios · 2026-12-10

## Seguridad e independencia

Los adaptadores exponen entropía ficticia, PRK, todas las claves, candidatos y trazas. Exigen `--public-test-vectors`. Nunca introducir frases reales. Es un experimento de derivación, no un gestor ni una herramienta de recuperación de producción. No proporciona borrado seguro de secretos.

Rust y Python comparten especificación y vectores JSON públicos, no código del protocolo. Rust utiliza HKDF/HMAC/SHA-256 de RustCrypto y bip39. Python utiliza HKDF de cryptography, hashlib/hmac estándar e implementación independiente de codificación y validación BIP39 con el diccionario oficial inglés incluido. No se han escrito primitivas hash, cifrado, HMAC o HKDF propias. Las bibliotecas son dependencias, no una garantía de independencia de todos los motores criptográficos subyacentes.

## Preparación — puede necesitar red

Ejecutar desde la raíz con Python y Rust/Cargo disponibles. Entorno probado: macOS arm64, rustc/cargo 1.100.1, Python 3.14.7, cryptography 51.0.1 y Unicode Python 16.0.0. Cargo.lock fija versiones Rust; requirements fija paquetes Python directos y transitivos instalados. [Avisos de terceros](THIRD_PARTY_NOTICES.md) recoge metadatos y procedencia/checksum del diccionario.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r reference/python/requirements.txt
cargo fetch --manifest-path core/Cargo.toml --locked
cargo build --manifest-path core/Cargo.toml --offline --locked
```

En este equipo faltaba Rust y se instaló en caché aislada mediante rustup oficial, perfil mínimo y `--no-modify-path`. No se cambió ningún archivo de inicio de la terminal. Para utilizar esa instalación local, definir estas variables solo para la sesión:

```sh
export CARGO_HOME="$HOME/.cache/autarke-m2/cargo"
export RUSTUP_HOME="$HOME/.cache/autarke-m2/rustup"
export PATH="$CARGO_HOME/bin:$PATH"
```

El entorno Python está en `.venv/` local. El repositorio no incluye compiladores, crates ni wheels. Un equipo nuevo necesita descargas previas o herramientas y caché preparadas. Ejecutar offline no convierte el checkout en un kit autónomo de compilación offline. La preparación no es telemetría del producto.

## Interoperabilidad

```sh
cargo test --manifest-path core/Cargo.toml --offline --locked
.venv/bin/python -m unittest discover -s tests -p test_reference.py -v
.venv/bin/python tests/verify.py
```

`tests/verify.py` lee vectores fijos sin reescribirlos, ejecuta ambos adaptadores y compara el JSON campo a campo: dominio, bytes del usuario mediante serialización, frase, entropía, PRK, siete claves, prefijo exacto, contadores/mensajes/HMAC, posiciones rechazadas, textos y límites de candidatos, consumo y contraseña. Los avisos son orientativos, no entradas; clasificar nuevos caracteres Cf puede depender de la versión Unicode.

Los 27 vectores incluyen cuatro perfiles para entropías públicas cero/FF/secuenciales, puertos y www explícitos, usuarios vacíos y Unicode, revisión/dominio/usuario máximos, rechazo real de composición en los tres perfiles restringidos, PIN con cero inicial y valores predeterminados. SHA-256 de `derivation-v1.json`: `ce69a9c351093a3337f7184ecf984c0ee11abd6ca987f2cfb7c83b88384a6db3`.

Procedencia explícita: Python generó las expectativas y Rust comprobó cada campo por separado. El formato conocido, caso 1 RFC 5869, caso 1 HMAC RFC 4231 y resultados BIP39 públicos cero/FF aportan anclas independientes. Coincidir no es prueba de seguridad. La suite también ejercita los 2048 índices de primera palabra BIP39 en codificación y decodificación independientes y un corpus determinista de 256 identidades ficticias.

## Límites y entradas inválidas

Las pruebas unitarias cubren los 256 valores de byte por perfil, todos los controles C0/C1/DEL, longitudes UTF-8, límites de normalización, separación de campos, ceros iniciales, rechazo de candidato completo, continuidad del flujo y agotamiento del contador 4294967295 sin recorrer miles de millones de bloques. Los negativos cruzados cubren checksum/palabras/cantidad, UTF-8/surrogates, revisiones, perfiles, autoridades URL, puertos, IP, longitudes, campos/versiones desconocidos, duplicados JSON y líneas demasiado grandes. Tras una línea grande se comprueba la recuperación del adaptador en la siguiente solicitud. `{}` es JSON estructuralmente válido pero falla con `invalid_domain`, no como error de sintaxis JSON.

## Funcionamiento offline

En este macOS, la siguiente política del sistema bloquea red para la suite y sus procesos hijos. Primero se intenta conectar a loopback numérico y se exige EPERM/EACCES, demostrando bloqueo efectivo en lugar de depender de un destino no disponible. Después se ejecutan ambas implementaciones. Cargo utiliza caché con `--offline --locked`.

```sh
/usr/bin/sandbox-exec -p '(version 1)(allow default)(deny network*)' .venv/bin/python tests/verify.py --require-network-denied
/usr/bin/sandbox-exec -p '(version 1)(allow default)(deny network*)' cargo test --manifest-path core/Cargo.toml --offline --locked
/usr/bin/sandbox-exec -p '(version 1)(allow default)(deny network*)' .venv/bin/python -m unittest discover -s tests -p test_reference.py -v
```

En otras plataformas utilizar aislamiento equivalente; no se afirma haber probado aislamiento multiplataforma. Las pruebas unitarias Rust también compilaron el código de pruebas actualizado con la red bloqueada.

## Contrato del adaptador

Un objeto JSON UTF-8 por línea, máximo 65536 bytes incluido LF final cuando exista. Se responde con un objeto JSON por línea. `derive` (operación predeterminada) exige `mnemonic`, `domain`, `username`; `revision` predeterminada 1, `profile` `standard-v1`, `strip_www` false y `protocol` `autarke/v1`. Null explícito es inválido. Sin protocolo o perfil alternativo automático. `normalize` (domain y strip_www opcional), `decode` (mnemonic) y `from_entropy` (64 dígitos hex exactos) son auxiliares de prueba pública. Rechazar campos desconocidos. Introducir datos por stdin, no poner frases en argumentos ni variables de entorno.

Éxito: `{"ok":true,"result":...}`; fallo: `{"ok":false,"error":"class"}` sin reproducir entradas. La derivación expone intermedios deliberadamente. `rejected_offsets` y `end_offset` son posiciones absolutas del flujo HMAC: índices desde cero y cantidad exclusiva de bytes consumidos, respectivamente. `blocks` incluye bloques generados con su sufijo sobrante; no generar bloques futuros antes de necesitarlos. `candidates` incluye candidatos completos rechazados y el final aceptado.

Para regenerar deliberadamente: `.venv/bin/python tests/build_vectors.py --public-test-vectors`, revisar cambios, repetir comprobación Rust/Python y actualizar el digest registrado. Las pruebas ordinarias nunca regeneran expectativas.

## Interfaces y uso de M3

**Experimento no publicado: solo semillas públicas ficticias.** Abrir `recovery.html` directamente como archivo en un navegador compatible. No necesita servidor, scripts vecinos, paquetes, CDN ni conexión. El selector cambia todos los mensajes entre inglés y español sin persistencia. Introducir frase y parámetros, revisar dominio canónico/www, recuperar y mostrar o copiar explícitamente. Limpiar antes de salir. Limpiar campos no borra el historial del portapapeles. No se muestran claves intermedias.

Terminal separada, desde repositorio con entorno preparado: `.venv/bin/python recovery_cli.py --lang es` o `--lang en`. Depende de terminal, Python/cryptography, `recovery/cli_core.py` y archivos de parseo/diccionario de referencia; es independiente de la aplicación original, pero no un binario de un archivo. Rechaza redirección, argumentos secretos y trazas. Frase/usuario sin eco; cada respuesta en una línea. SHOW/MOSTRAR revela una vez. No se elimina de forma fiable el historial de pantalla.

## Compilación y herramientas de desarrollo M3

`python3 tools/build_recovery.py` reúne determinísticamente `recovery/layout.html`, `engine.js`, `ui.js`, `style.css`, diccionario y aviso MIT en el HTML raíz, calcula hashes CSP y escribe `recovery.html.sha256`. `--check` compara sin reescribir. Ni compilación ni ejecución descargan recursos. Un checksum solo ayuda si su valor esperado procede de una fuente confiable; el archivo acompañante no autentica por sí solo una sustitución maliciosa.

La automatización es dependencia de desarrollo separada de la distribución. La preparación utilizó estas descargas, fuera de la ejecución offline:

```sh
npm install --prefix "$HOME/.cache/autarke-m3" playwright@1.58.2
"$HOME/.cache/autarke-m3/node_modules/.bin/playwright" install firefox webkit
```

El script utiliza por defecto la caché probada. `AUTARKE_BROWSER_TOOLS` permite otro prefijo npm. Chromium usa `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome` en un perfil temporal de pruebas; adaptar esa ruta en otras plataformas. No se modificaron perfiles del usuario ni preferencias de automatización Safari. Ejecutar sin elegir motores intenta todos y actualmente falla al arrancar Firefox; seleccionar `chromium webkit` reproduce las pruebas completadas.

## Interoperabilidad y negativos M3

```sh
python3 tools/build_recovery.py --check
shasum -a 256 -c recovery.html.sha256
node tests/js_recovery.cjs
.venv/bin/python -m unittest discover -s tests -p test_recovery.py -v
node tests/browser_recovery.cjs chromium webkit
/usr/bin/sandbox-exec -f tests/offline.sb .venv/bin/python -u tests/offline_recovery.py --browser chromium --browser webkit
```

`tests/js_recovery.cjs` evalúa el motor distribuido independiente y compara su resultado ordinario (contraseña y siete campos de parámetros/avisos) con los 27 vectores fijos y adaptadores Rust/Python. Compara 128 derivaciones adicionales entre los tres lenguajes; prueba los 256 bytes en cuatro perfiles (1024 casos sintéticos), continuación tras candidatos, serialización, agotamiento y completar con último byte, 102 negativos, cancelación, diferencias Unicode y diccionario alterado. JavaScript no devuelve trazas ni claves. Las pruebas añaden exportaciones privadas solo a una copia evaluada del código; el HTML no distribuye una interfaz de pruebas.

`tests/test_recovery.py` contiene ocho pruebas con subcasos: 27 vectores del motor de terminal, prohibición de rutas de trazas, negativos, rechazo sin TTY/argumentos secretos, pseudoterminal real para mostrar en inglés y descartar en español, frase inválida sin eco/traceback e integridad del archivo/CSP/recursos. Se prueba getpass en TTY real, no solo con entradas simuladas. La regresión Rust/Python original de 4875 casos también volvió a pasar con tráfico IP bloqueado.

`tests/browser_recovery.cjs` abre el HTML `file://` real, selecciona ambos idiomas, introduce los 27 vectores, verifica previsualizaciones, limpieza y ocultación; después prueba copiar o su alternativa explícita, campos inválidos, rechazo de saltos sin sanitización silenciosa, invalidación del resultado, temporizadores mediante reloj de navegador, pagehide, almacenamiento vacío/no disponible y anchura móvil. Solo usa datos ficticios. Las capturas vacías o limpiadas quedan en la caché local de herramientas.

## CSP y aislamiento offline M3 efectivos

En Chromium 158.0.8127.108 y Playwright WebKit 26.0 pasaron los 27 vectores y la interfaz normalmente y con tráfico IP denegado por macOS. `tests/offline.sb` deniega red y permite únicamente sockets Unix necesarios para IPC de procesos/perfiles. Antes de probar, TCP loopback debe fallar con EPERM/EACCES; no basta con que el destino no responda. La política más estricta que prohíbe toda red también pasó JS/terminal, pero impedía a Chromium enlazar su socket Unix local; por ello se permite solo esa clase IPC. El aislamiento IP se limita a procesos probados, no a todos los servicios del sistema.

Las pruebas CSP intentan script/estilo no autorizados, imagen remota, URL base, fetch y formulario; exigen eventos correspondientes de violación y comprueban que los hashes autorizados dejan derivar. Una copia local con script alterado y hash original queda desactivada. No se inspeccionan PRK ni sectores en salidas ordinarias porque no se devuelven. La inspección del código se complementa con vigilancia de solicitudes y bloqueo del sistema.

Safari nativo 27.0.1 pasó una prueba manual local limitada de `root-0-standard-v1`, previsualización, vaciado de frase, contraseña oculta/visible y limpieza. No se habilitó Allow Remote Automation, que estaba desactivado; la preferencia se conservó. No es suite completa Safari ni prueba Safari nativa con aislamiento IP. WebKit no sustituye todas las versiones Safari.

Firefox: se descargó Playwright Firefox 146.0.1, pero no arrancó: `sandbox_extension_issue_file_to_process ... Operation not permitted`, `RenderCompositorSWGL failed mapping default framebuffer` y timeout. `node tests/browser_recovery.cjs firefox` reproduce el intento. No se deduce compatibilidad ni fallo criptográfico; queda pendiente. No omitir esta limitación al anunciar soporte.

## Revisión de memoria y exposición M3

El código distribuido no tiene APIs de persistencia/red ni registros. El navegador solo deriva Password Key HMAC como clave Web Crypto no exportable, sobrescribe buffers cuando es viable y descarta referencias; no produce PRK ni otros sectores. Se prueba limpieza, ocultación, cancelación y eventos/temporizadores en DOM. No demuestra borrado físico, internals BFCache, swap/volcados ni protección ante extensiones hostiles. Cadenas inmutables JavaScript/Python e internos criptográficos no se controlan de forma garantizada.

Se observaron escrituras explícitas aceptadas en portapapeles Chromium/WebKit local, seguidas de sobrescritura vacía explícita. No se inspeccionó el portapapeles anterior del usuario ni se demuestra borrar historiales; existe mensaje bilingüe si se deniega permiso. Revelar en terminal puede dejar la contraseña en pantalla. Normalizar CRLF a LF en textarea no cambia derivaciones válidas porque ambos saltos son inválidos para dominio/usuario y separadores equivalentes de frase. Son límites documentados, no garantías.

## Resultados de cierre M4 — 2026-12-13

[Registro](M4_ACCEPTANCE.md) y [compilación/lista](MACOS_BUILD.md) separan sistema real/pruebas asistidas de simulaciones. Reales: perfil/certificado/dispositivo/permisos, DP Keychain, contraseña/Touch ID, denegación sin interacción, cancelación/reapertura, frase incorrecta/correcta y reparación, revisión, papelera/restauración/purga, eliminación autenticada y cancelación conservando cifrado exacto/ambas claves protegidas. Pantalla/suspensión observadas bloqueadas a unos 40 segundos, antes de inactividad en 300; temporizador real reducido superado y valores restaurados. Teclado/etiquetas EN/ES revisados; propietario confirma revisión limitada VoiceOver.

Regresión superada: 14 Rust (8 históricas+6 de ejecución), 4875 casos exactos Rust/Python cada uno, 27 fijos+128 derivaciones entre tres lenguajes, 102 inválidos JS/1024 muestreos, ocho pruebas de recuperación, suites Chromium/WebKit reales de archivo/CSP/portapapeles, 41 comprobaciones nativas, siete pruebas independientes de bóveda y quince de referencia. Los harnesses exigieron denegación IP. Suites del modelo usan claves ficticias aportadas y fallos Keychain explícitamente simulados; no acreditan autenticación del sistema. -34018 de ejecutable sin permisos es control negativo esperado, no resultado de aplicación firmada.

Comprobador firmado con mismos permisos acredita EPERM/EACCES IPv4/IPv6, obtiene claves protegidas reales y reabre archivo real en el mismo proceso. Python con IP denegada descifra sus bytes cifrados y la salida UI coincide con Rust/Python/JavaScript. Sandbox externo anidado provocó trap en libsecinit antes de main; se conservó App Sandbox propio para probar denegación IP firmada. Sin afirmar desconexión global del sistema.

Logs: búsqueda acotada Autarke/KeychainProbe sin secuencias conocidas de frase/contraseñas ficticias; no implica borrado de todo artefacto. Fallos RNG/escritura inyectados, no físicos. Logs y captura cifrada previa a limpieza en build/acceptance excluido. Persisten límites históricos Safari/Firefox. Hashes HTML/vectores intactos; sin regenerar expectativas.

## Ejecución de pruebas M5

Prepara el entorno Python aislado según [Recuperación soberana](SOVEREIGN_RECOVERY.md). Ejecuta `build/m5-python/bin/python tools/test_sovereignty.py` desde la raíz en macOS. Ejecuta las pruebas unitarias Rust, compila la sonda nativa de archivos, verifica el bloqueo IP y ejecuta la interoperabilidad Python/Rust y las pruebas de transacciones Swift. Usa `tests/vectors/sovereign-m5-v1.json` con su frase ficticia pública. Las pruebas nativas sobre archivos y FFI no representan autenticación física en Keychain. El [informe M5](MILESTONE_REPORT.md) recoge los casos reales y pendientes.

## Casos de aceptación firmada M5

La [matriz de aceptación](M5_ACCEPTANCE.md) distingue casos firmados, asistidos, automatizados y con fallos inyectados. La sonda Swift offline confirma un estado cercano a 16 MiB, rechaza exceder el límite y comprueba la compactación autorizada y la integridad operativa. Ejecuta el ejemplo generado con las características habituales y compáralo con la prueba de diagnóstico `--features sovereign,gf256/thread-rng`. La segunda habilita la implementación predeterminada de la dependencia solo para el diagnóstico.

## Pruebas de cierre M5

El ejecutor M5 incluye alta interrumpida con custodio simulado, lecturas protegidas canceladas o no coincidentes, reconocimiento parcial por digest, límites de programación y bloqueo de AppModel con notificación de suspensión inyectada. Usa la sonda firmada para evidencia de Keychain, interrupción y reapertura reales. Consulta [compilación macOS](MACOS_BUILD.md) y el [registro de aceptación](M5_ACCEPTANCE.md).
