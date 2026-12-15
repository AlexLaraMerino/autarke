# Especificación del protocolo

## Especificación de red M6.1 · 15 de diciembre de 2026

M5 y la derivación determinista v1 conservan sus contratos existentes. El [borrador versionado de Autarké Network](NETWORK_PROTOCOL.md) especifica transporte, autoridad, formatos de evento, descubrimiento y época, y criterios. El paquete cifrado separado y el compañero opcional de época requieren aprobación. Los `.autarke`, fragmentos, Ledger y recuperación conservan sus bytes y garantías propias.

## Material histórico

**Estado M4 — 2026-12-13:** aceptación experimental superada en el Mac registrado, solo datos ficticios. Véase [evidencia real/simulada](M4_ACCEPTANCE.md). Sin autorizar producción, publicación ni M5.

[English](../../SPECIFICATION.md) · [Índice](README.md)

Estado: especificación de derivación M1 aprobada por el propietario; experimental, sin auditoría · 2026-12-10

## Alcance y aprobación

El propietario aprobó P-01–P-04 el 2026-12-10. Este documento fija los bytes de derivación `autarke/v1` y la normalización `domain-v1` para M2. La aprobación no es una garantía de seguridad ni una versión pública estable. M3 añade recuperación local independiente de contraseñas individuales sin cambiar estos bytes. Conversiones asimétricas, persistencia, red y artefactos soberanos quedan fuera de M1–M3. Solo se permiten semillas y credenciales ficticias durante el desarrollo.

## P-01 — Derivación raíz

Decodificar la frase BIP39 inglesa oficial a sus **32 bytes** originales, validando checksum. No usar PBKDF2 BIP39, su semilla de wallet de 64 bytes ni passphrase adicional. Generar entropía de identidad exclusivamente mediante el CSPRNG del sistema; M2 utiliza entropía pública fija y no ofrece creación de identidades para producción.

Aplicar HKDF-SHA256 completo conforme al [RFC 5869](https://www.rfc-editor.org/rfc/rfc5869.html). El salt son los 15 bytes ASCII exactos `autarke/v1/root`, sin NUL ni salto de línea. `PRK = HMAC-SHA256(key=salt, message=entropy)`. Expandir independientemente cada info siguiente a 32 bytes. Como SHA-256 produce 32 bytes, `OKM = HMAC-SHA256(key=PRK, message=ASCII(info) || 0x01)`. El byte final es el índice de bloque HKDF, no el carácter ASCII `1`. Utilizar bibliotecas HKDF consolidadas; estas ecuaciones especifican su comportamiento obligatorio.

| Sector | Info ASCII exacto | Bytes de salida |
| --- | --- | --- |
| Password Key | `autarke/v1/password` | 32 |
| Vault Key | `autarke/v1/vault` | 32 |
| Sync Key Material | `autarke/v1/sync` | 32 |
| Discovery Key | `autarke/v1/discovery` | 32 |
| Authority Key Material | `autarke/v1/authority` | 32 |
| Backup Key Material | `autarke/v1/backup` | 32 |
| History Key Material | `autarke/v1/history` | 32 |

Los info no llevan longitud, terminador ni salto de línea. No derivar un sector de otro. Las conversiones asimétricas quedan pendientes; estos bytes todavía no son claves privadas Ed25519/X25519 especificadas. No persistir frase, entropía, PRK ni claves soberanas en software operativo. Los datos públicos y trazas de pruebas explícitas solo contienen raíces ficticias.

## P-02 — Serialización y flujo HMAC

`u32be(x)` codifica un entero sin signo en exactamente cuatro bytes big-endian. `LP(b) = u32be(len(b)) || b`; las longitudes cuentan bytes, no puntos de código. No añadir BOM, separador, terminador NUL, JSON, versión adicional ni salto de línea al mensaje.

```text
prefix = LP(ASCII("autarke/v1/credential"))
      || LP(UTF8(canonical_domain))
      || LP(UTF8(exact_username))
      || u32be(revision)
      || LP(ASCII(profile_id))
message(counter) = prefix || u32be(counter)
block(counter) = HMAC-SHA256(key=PasswordKey, message=message(counter))
stream = block(0) || block(1) || ... || block(4294967295)
```

La longitud del contexto es 21 (`00000015`). La revisión válida va de 1 a 4294967295; inicial y predeterminada 1, nunca 0. El contador comienza en 0 y aumenta por bloque; revisión y contador son distintos. Consumir bytes en el orden del digest. Conservar bytes sobrantes entre candidatos. Generar otro bloque solo cuando haga falta. Tras el último byte del contador 4294967295, solicitar otro falla con `counter_exhausted`; nunca desbordar ni reutilizar bloques. Completar la contraseña con ese último byte es válido. No hay un pequeño límite arbitrario de reintentos en el protocolo; la cancelación puede fallar sin producir otra contraseña.

### Alfabetos y perfiles exactos

```text
full = ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%&*+-_
alphanumeric = ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789
numeric = 0123456789
```

| Identificador | Longitud | Tamaño | Aceptar byte b si | Composición |
| --- | --- | --- | --- | --- |
| `standard-v1` (predeterminado) | 24 | 72 | b < 216 | Una mayúscula ASCII, minúscula, cifra y símbolo como mínimo |
| `extended-v1` | 32 | 72 | b < 216 | Igual que standard |
| `compatible-v1` | 16 | 62 | b < 248 | Una mayúscula ASCII, minúscula y cifra como mínimo |
| `pin-v1` | 6 | 10 | b < 250 | Sin restricciones de composición; conservar ceros iniciales |

Rechazar cada byte igual o superior al umbral; de lo contrario añadir alphabet[b módulo tamaño] al candidato. Al alcanzar la longitud, aceptarlo si cumple composición. Si no, descartar el candidato **completo** y continuar desde la posición actual, incluidos los bytes sobrantes del bloque. No reiniciar contadores, alinear bloques, reciclar bytes rechazados ni parchear caracteres. Símbolo es uno de los diez símbolos exactos. La salida es texto ASCII, también en PIN. El rechazo de candidatos completos conserva uniformidad sobre cadenas permitidas bajo la hipótesis de flujo seudoaleatorio; es razonamiento del diseño, no prueba de seguridad de implementación.

Una rotación calcula una revisión propuesta; solo activar la revisión tras confirmación manual explícita del cambio en el servicio. M2 no tiene estado ni flujo de rotación; el llamador suministra la revisión. Un PIN de seis cifras tiene un millón de posibilidades y necesita un destino que limite intentos.

## P-03 — Gramática exacta domain-v1

La gramática es deliberadamente pequeña e independiente de parsers del sistema. La entrada es UTF-8 válido formado exclusivamente por ASCII imprimible U+0021–U+007E, salvo barra inversa. Rechazar espacios, controles y todo carácter no ASCII incluso en partes descartadas; no recortar, decodificar porcentajes, reparar ni convertir IDNA. Las rutas Unicode podrán introducirse aparte como datos descriptivos en aplicaciones futuras. Aceptar Punycode como etiquetas ASCII explícitas, sin decodificar ni afirmar validez semántica IDNA.

```text
input       = [ scheme ] authority [ tail ]
scheme      = "http://" / "https://"             ; ASCII case-insensitive
; authority ends at first "/", "?" or "#", or end of input
hostport    = hostname [ ":" port ]
authority   = hostport                          ; no userinfo, brackets or @
hostname    = label *( "." label ) [ "." ]
label       = alnum / alnum *61(ldh) alnum       ; 1..63 bytes
alnum       = ASCII letter / ASCII digit
ldh         = alnum / "-"
port        = 1*DIGIT                            ; decimal, value 1..65535
tail        = ( "/" / "?" / "#" ) *allowed_ascii
allowed_ascii = %x21-5B / %x5D-7E                 ; printable ASCII except backslash
```

`*61(ldh)` significa de cero a 61 caracteres interiores. `allowed_ascii` es el mismo conjunto permitido en la entrada. Un signo de dos puntos en la autoridad solo separa el puerto; se permite exactamente uno. Rechazar otros esquemas, `//host`, credenciales incrustadas, hosts y puertos vacíos. El resto de la cola es opaco; `@` en ruta o consulta no es una credencial incrustada. Un prefijo de esquema no admitido falla la validación de autoridad, sin recurrir a otro parser.

Normalizar en este orden:

1. Validar todos los caracteres. Retirar el esquema admitido sin distinguir mayúsculas y separar por el primer delimitador de cola.
2. Rechazar credenciales y autoridad malformada; separar puerto decimal opcional. Aceptar ceros iniciales de entrada, comparar dígitos significativos con 65535 sin desbordamientos, exigir valor positivo y representar sin ceros iniciales. Conservar cualquier puerto válido explícito, incluidos 80 y 443; ausente es distinto de un puerto predeterminado explícito.
3. Eliminar **como máximo un** punto final del hostname; otro punto final falla por etiqueta vacía. Convertir ASCII a minúsculas. Validar etiquetas y longitud de hostname de 1..253 bytes tras retirar ese punto y antes de elegir www; excluir el puerto. Sin guiones extremos, guiones bajos ni etiquetas vacías.
4. IPv4 decimal con puntos queda aplazado: rechazar exactamente cuatro etiquetas decimales si todas, ignorando ceros iniciales, tienen valor 0..255. Rechazar sintaxis IPv6 o corchetes. Otros nombres locales numéricos y etiquetas numéricas siguen siendo DNS; M2 no resuelve ni interpreta formas alternativas de IP. No consultar DNS ni bases de equivalencias.
5. Predeterminado `strip_www=false`. Si el llamador elige explícitamente true y el host empieza por `www.`, eliminar solo ese prefijo. Validar resultado no vacío y que no sea un literal IPv4 aplazado; por ejemplo, quitar www a `www.127.0.0.1` falla. No eliminar el nombre local `www` ni prefijos repetidos recursivamente. Añadir puerto canónico si existe.

Ejemplos: `HTTPS://WWW.Example.COM.:00443/a?x=1#f` → `www.example.com:443`; con elección explícita de quitar www → `example.com:443`. `example.com` y `example.com:443` son identidades distintas, como subdominios y extensiones. Aceptar `localhost`, `xn--bcher-kva.example` y `123`. Rechazar `example.com..`, `https://user@example.com`, `a..b`, `http://[::1]`, `127.0.0.1`, `example.com:0`, `example.com:65536` y hosts Unicode.

Conservar permanentemente el dominio canónico elegido en futuros metadatos de recuperación. No hace falta reaplicar la elección www ni URL original: recuperar con dominio canónico almacenado y `strip_www=false`. Domain-v1 debe ser idempotente sobre sus resultados. La autorización del origen de autocompletado es independiente y no está implementada.

## P-04 — Frase y usuario

Importar frases solo con letras ASCII y separadores SP (0x20), HT (0x09), LF (0x0A), CR (0x0D). «Saltos de línea» significa CR/LF, no VT ni FF. Retirar separadores extremos, separar secuencias y pasar A–Z ASCII a minúsculas. Exigir exactamente 24 palabras del diccionario oficial inglés BIP39 en su orden original. Sin abreviación, corrección automática, normalización Unicode, caracteres no ASCII, PBKDF2 ni passphrase adicional.

Convertir cada palabra a su índice de 11 bits y concatenar 264 bits en orden, primero el bit más significativo. Los primeros 256 bits son la entropía; los ocho últimos deben coincidir con el primer byte de SHA-256(entropía). Rechazar discrepancias. Véase [BIP39](https://bitcoin.org/bip/39/). La documentación de pruebas fija procedencia y checksum del diccionario incluido; no se descarga al ejecutar.

El usuario es una secuencia válida de escalares Unicode en UTF-8 estricto, de 0..1024 bytes inclusive. Se admite vacío. Conservar mayúsculas, espacios y secuencia de puntos de código: sin recorte, NFC/NFKC, plegado de mayúsculas ni reparación de saltos. Rechazar C0 U+0000–U+001F y C1 U+007F–U+009F (se incluye DEL explícitamente), surrogates aislados y UTF-8 inválido. Espacio U+0020, NBSP, caracteres combinantes, emoji y caracteres de formato siguen siendo válidos. Advertir sin cambiar salidas sobre espacios extremos o invisibles. M2 emite `edge_whitespace` para White_Space Unicode inicial/final e `invisible_characters` para categoría general Cf o White_Space distinto de U+0020. Los avisos son orientativos, no entradas de derivación. Una interfaz futura puede advertir sobre más invisibles sin cambiar bytes v1.

Para detección reproducible de extremos, White_Space es el conjunto fijo U+0009–U+000D, U+0020, U+0085, U+00A0, U+1680, U+2000–U+200A, U+2028–U+2029, U+202F, U+205F, U+3000; los controles prohibidos fallan antes. Cf puede seguir la base Unicode del entorno y no afecta a validez ni contraseñas.

## Contrato de pruebas y errores

M2 utiliza un adaptador de pruebas JSON por línea en stdin, no almacenamiento de credenciales de producción ni API de aplicación. Cada objeto produce un resultado. Exigir `--public-test-vectors` explícito para exponer entropía, PRK, todas las claves, mensajes, bloques, posiciones consumidas y rechazadas y candidatos fallidos. Nunca introducir raíces reales. Limitar solicitudes a 64 KiB por línea JSON, incluido LF final cuando exista; excederlo es error del adaptador, no otra contraseña. Las longitudes de serialización siguen siendo u32; el dominio de salida tiene como máximo 259 bytes y el usuario 1024.

Rechazar campos, operaciones, versiones y perfiles desconocidos; booleanos y flotantes no son revisiones enteras. No devolver contraseña ante errores. Clases estables: `invalid_request`, `invalid_domain`, `invalid_username`, `invalid_revision`, `invalid_profile`, `invalid_mnemonic`, `invalid_entropy`, `counter_exhausted`. No reproducir entradas en errores. Validar dominio, usuario, revisión, perfil y frase antes de derivar. Rechazar campos JSON duplicados y UTF-8 malformado. Un adaptador futuro podrá imponer cancelación o errores de recursos explícitos sin elegir silenciosamente otra salida.

Los vectores públicos deben incluir entropías ficticias cero/FF/secuenciales, todos los sectores, PRK, prefijo exacto, mensajes y HMAC por bloque, posiciones rechazadas, límites de candidatos, rechazo de composición y contraseñas finales. Incluir todos los perfiles, PIN con ceros, revisiones extremas, usuario de 1024 bytes, diferencias Unicode, límites de dominio y entradas inválidas. Flujos sintéticos cubren cada umbral y agotamiento sin calcular 2^32 bloques. Los resultados conocidos RFC 5869 y BIP39 anclan primitivas y codificación aparte de la coincidencia entre lenguajes.

## Fuera del hito y límites de seguridad

M3 implementa interfaces experimentales HTML y de terminal para recuperación. M4 añade bóveda nativa, generación y retención operativa experimental según se detalla abajo; aceptación real de custodia superada en el Mac registrado. Red, conversiones asimétricas, historial soberano y recuperación `.autarke` completa quedan para hitos posteriores. Conservar especificaciones antiguas y vectores; rechazar versiones desconocidas sin alternativas automáticas. Raíz comprometida, malware, pérdida de metadatos, límites de revocación y PIN cortos permanecen en [Riesgos](RISKS.md). Coincidir en M2 solo verifica interoperabilidad probada, no separación de claves, resistencia a canales laterales, borrado seguro ni auditoría independiente.

## Contrato de interfaces de recuperación M3

El propietario aceptó provisionalmente M1/M2 experimental y autorizó M3. Se mantiene `autarke/v1`, normalización `domain-v1`; no cambian campos criptográficos, alfabetos ni versión.

`recovery.html` es un archivo autónomo abierto directamente con `file://`. Incluye código, estilos y diccionario inglés; no necesita servidor ni paquetes al ejecutarse. JavaScript implementa el protocolo independientemente de Rust/Python y usa SHA-256, HKDF completo y HMAC de Web Crypto. Solo deriva Password Key como CryptoKey no exportable; no materializa PRK ni otros sectores como salida ordinaria. Verifica checksum del diccionario antes de habilitar recuperación. Si falta Web Crypto, no hay sustituto criptográfico ni degradación.

Entradas: frase, dominio original, elección explícita de conservar/quitar un www, usuario exacto, revisión e identificador fijo de perfil. El dominio previsualizado es el serializado. Las áreas de texto conservan saltos prohibidos para rechazarlos, en lugar de eliminarlos silenciosamente como pueden hacer campos de una línea. HTML puede normalizar CRLF a LF, pero ambos son inválidos en dominio/usuario y separadores equivalentes permitidos en la frase; no cambian bytes de derivaciones aceptadas. La revisión acepta de 1 a 10 dígitos decimales ASCII dentro de u32. Conservar todos los parámetros; una frase correcta no identifica automáticamente la revisión adecuada.

El resultado empieza oculto. Se puede mostrar/ocultar y copiar explícitamente. Editar parámetros invalida la contraseña anterior. Se vacía la frase al enviar; limpiar vacía frase, dominio, usuario y resultado y restaura valores iniciales. Ocultar/salir de página, restauración BFCache y dos minutos de inactividad activan limpieza de campos de mejor esfuerzo; el resultado visible se oculta tras 30 segundos. Un identificador de generación descarta resultados asíncronos antiguos tras editar o limpiar. El código distribuido no utiliza almacenamiento, telemetría, envío de formularios, red ni acceso automático al portapapeles. Vaciar portapapeles exige otra acción explícita y no elimina historiales.

`recovery_cli.py` es una entrada Python interactiva separada. Su ruta sin trazas comparte ayudantes validados de parseo y serialización Python, sin invocar adaptadores experimentales. Exige TTY, rechaza argumentos secretos y redirección de entrada/salida, oculta frase/usuario, previsualiza dominio y solo muestra contraseña una vez tras SHOW/MOSTRAR. Todos los mensajes son bilingües. La entrada es por líneas: introducir cada respuesta y las 24 palabras en una línea; no se admite pegar varias líneas. Se intenta vaciar entrada TTY pendiente al salir. Necesita Python y los archivos y dependencias documentados; no es un ejecutable autónomo de un solo archivo.

Ninguna interfaz muestra PRK, claves sectoriales, bloques HMAC ni candidatos rechazados durante el uso ordinario. No hay recuperación de bóveda, generación de secretos ni custodia raíz. Estas herramientas no pueden borrar de forma segura cadenas inmutables, objetos nativos, memoria de terminal/navegador ni copias del sistema. La CSP restringe el archivo, no impide que un autor malicioso sustituya código y política. Véanse [Seguridad](SECURITY.md), [Pruebas](TESTING.md) e [Informe](MILESTONE_REPORT.md).

## M4 — implementado y aceptado experimentalmente

P-06.1–P-06.8 se especificaron antes de implementar el 2026-12-10. Aceptación real terminada el 2026-12-13; [evidencia](M4_ACCEPTANCE.md). [Formato de bóveda](VAULT_FORMAT.md) conserva contrato exacto de bytes/esquema/transacciones. Derivación v1, normalización v1 y vectores aprobados no cambian.

SwiftUI llama al motor Rust sin trazas dentro del proceso. Solo deriva Password Key/Vault Key para custodia operativa. Identidades nuevas: 256 bits aleatorios del sistema y frase BIP39 de 24 palabras de solo lectura, confirmando 1/12/24. Restaurar valida BIP39, autentica archivo existente antes de reparar claves y exige autorización expresa para crear una bóveda vacía ausente. Raíz descartada al terminar/cancelar/bloquear.

Título/URL/usuario descriptivo/notas son descriptivos. Dominio, bytes UTF-8 exactos de usuario, revisión y perfil determinan contraseña; formas Unicode canónicamente equivalentes con bytes distintos siguen siendo distintas en estado/igualdad Swift. Renovar prepara salidas anterior/candidata, exige confirmación y conserva parámetros anteriores cifrados. Confirmación de servicio externo ejercitada solo como simulación ficticia. Generador convencional separado: 8..128, inicial 24/todos los grupos, rechazo de bytes/candidatos completos y uno de cada grupo elegido; máscaras vacías/inválidas fallan. Frase sola no recupera contraseñas convencionales/notas.

Producción crea elementos Data Protection Keychain con synchronizable=false y AccessControl(WhenUnlockedThisDeviceOnly,userPresence). Lecturas verifican atributos públicos y usan ACL persistida con LocalAuthentication. No se interpreta igualdad de objetos SecAccessControl opacos como parser de política. Evidencia positiva, denegación sin interacción y cancelación reales separadas de fallos inyectados.

Bloquear invalida tareas/contextos y limpia estado/resultados. Valores iniciales: inactividad 300 segundos y portapapeles propio 30; límites configurables 30..3600 y 10..300. Perder foco por sí solo no bloquea. EN/ES y sistema/claro/oscuro disponibles. Sin sobres/historial soberanos, red ni implementación M5.

## Formatos portables experimentales de M5

El protocolo determinista existente sigue en v1. M5 versiona por separado el respaldo soberano, los fragmentos 2 de 3 del cifrado y Ledger cifrado. Los bytes exactos, suites, reglas JSON y permisos se especifican en [Respaldo soberano](SOVEREIGN_BACKUP_FORMAT.md), [Respaldo distribuido](DISTRIBUTED_BACKUP_FORMAT.md) y [Ledger](LEDGER_FORMAT.md). Consulta el [informe M5](MILESTONE_REPORT.md) para el estado de validación.
