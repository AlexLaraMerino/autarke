# Registro de aceptación experimental de M5 · 14 de diciembre de 2026

[English](../../M5_ACCEPTANCE.md) · [Historial de hitos](MILESTONE_REPORT.md)

## Aceptación interactiva · 15 de diciembre de 2026

**M5 aceptado experimentalmente el 15 de diciembre de 2026.** Este apartado sustituye las notas anteriores de estado abierto. Durante esta sesión se conservaron el protocolo, los algoritmos, la arquitectura y los formatos.

| Comprobación | Evidencia actual en la compilación firmada |
| --- | --- |
| Confirmación de exportación parcial | La interfaz de QA verificó los tres digests exactos y se confirmó la publicación. Se retiró la intención, el contador de Ledger pasó de uno a dos y una sonda firmada en un proceso nuevo verificó el único evento de respaldo añadido. Las exportaciones automáticas posteriores fueron operaciones separadas. |
| Respaldo vencido tras relanzar | Se eligió una carpeta desde la app firmada, se cerró y se ajustó solo la fecha de último éxito de la configuración ficticia. Tras relanzar y desbloquear mediante macOS, la app publicó el respaldo vencido y registró un evento. Python autenticó el archivo y sus tres eventos históricos con denegación IP. macOS identifica -25308 como `errSecInteractionNotAllowed`. El intento anterior sin interfaz se detuvo durante la autenticación, antes de ejecutar el programa. La prueba interactiva pasó sin cambios de producción. [Referencia de Apple Security](https://developer.apple.com/documentation/security/errsecinteractionnotallowed) |
| Revocación de escritura en el destino | La app firmada publicó primero en la carpeta QA seleccionada con permiso de escritura. Se retiró ese permiso mediante el sistema de archivos de macOS, conservando el marcador y el respaldo. Tras relanzar y desbloquear, la ejecución vencida confirmó cero archivos, conservó la intención pendiente y Ledger anterior. El SHA-256 del respaldo previo seguía intacto. La prueba verifica la revocación del permiso de escritura sobre un destino autorizado. El alcance es el permiso del directorio. [Guía de permisos de macOS de Apple](https://support.apple.com/en-gb/guide/mac-help/-mchlp1203/mac) |
| Suspensión física y bloqueo de pantalla | Con la autorización de firma pendiente, el propietario puso el Mac en reposo y, en un intento separado, bloqueó la pantalla. Al volver en ambos casos la interfaz firmada estaba bloqueada. Las sondas firmadas comprobaron la misma intención y exactamente los mismos cinco eventos. Tras desbloquear, el campo de frase estaba vacío y la interrupción seguía deshabilitada hasta volver a introducirla. |
| Interrupción autorizada con frase | Tras las dos pruebas de bloqueo, se volvió a introducir la frase ficticia y el propietario autorizó la firma protegida. La interfaz retiró la intención y una sonda firmada nueva comprobó un único evento `interrupt` tras los cinco anteriores. El respaldo previo a la revocación conservó su SHA-256. QA quedó bloqueada y el programa de prueba quedó desactivado. |
| USB | El propietario indicó que no dispone de USB y no había un disco externo físico conectado. Es una limitación no bloqueante dado que ya pasaron las pruebas aisladas de publicación y fallos del sistema de archivos. |

La evidencia está en `build/m5-interactive`. Se conservó la evidencia histórica aceptada y el código de la aplicación.

## Validación de cierre · 14 de diciembre de 2026

**M5 sigue abierto mientras queden comprobaciones interactivas.** Este apartado actualiza los pendientes anteriores sobre elementos atribuibles de Keychain e interrupciones de procesos firmados.

| Criterio | Evidencia de cierre |
| --- | --- |
| Alta parcial atribuible | La app prepara una bóveda v2 cifrada en el directorio local antes de añadir elementos protegidos. Abre la misma migración o verifica de nuevo el respaldo original, activa **Reanudar alta interrumpida**, introduce la frase y autoriza en macOS. Los elementos operativos protegidos deben coincidir con las claves derivadas. Una clave de firma existente debe corresponder al certificado y manifiesto preparados. En migración se conservan cambios posteriores de la bóveda v1 autenticada. Se preservan las bóvedas válidas y las claves que no se puedan vincular. Un elemento anterior sin estado preparado queda protegido porque no se puede atribuir. |
| Interrupciones reales | Se terminaron con SIGKILL sondas firmadas con servicios de Keychain ficticios independientes antes del renombrado de migración, tras el primer elemento de importación, tras el alta de dispositivo y antes del renombrado de compactación. Procesos firmados nuevos verificaron la bóveda v1 o el destino vacío, los elementos protegidos esperados y Ledger anterior. La cancelación asistida conservó la bóveda y el estado preparado. Los reintentos autenticados completaron las tres altas. Un duplicado sin vínculo se rechazó y se conservó. |
| Conciliación de exportaciones | La interfaz firmada reconoció un fragmento correcto, señaló dos ausentes, rechazó uno ajeno e impidió confirmar. Las pruebas nativas incluyeron archivos coincidentes reordenados o renombrados, duplicados e ilegibles. Una prueba transaccional confirmó la publicación, rechazó un reintento obsoleto sin duplicar el evento y registró una interrupción autorizada por la frase. Quedan las confirmaciones positivas equivalentes en la interfaz. Al confirmar se vuelven a verificar los digests. Una confirmación atómica retira la intención y registra el evento si corresponde. Una interrupción explícita requiere la frase y conserva las copias externas. |
| Destinos | El escritor real rechazó carpeta inexistente, escritura denegada por permisos POSIX, archivo preexistente, ENOSPC y una imagen HFS+ de 12 MiB desmontada. El disco principal no se llenó. No había soporte físico extraíble. La denegación POSIX no acredita revocación del permiso de un marcador de macOS. |
| Bloqueo y cancelación | Pasó la cancelación real de Keychain. La prueba nativa de AppModel comprobó el descarte de un resultado tardío de Ledger tras bloqueo manual, el de una recuperación tras inyectar una notificación de suspensión y el reinicio de la sesión de recuperación por inactividad. La suspensión física durante una operación M5 queda como prueba separada. |
| Regresión | Pasaron 4.875 casos M2 por motor, Chromium/WebKit y vectores congelados de M3, M4 nativo y offline y las suites M5 en Rust, Python y Swift. Se conservaron protocolo, criptografía, formatos y permisos de red. |

Se guardó el caso firmado de programación con marcador vencido y destino vacío. Al relanzar, macOS denegó el acceso interactivo a Keychain con -25308 antes de que se ejecutara el respaldo. La ventana firmada dejó de estar accesible a la automatización. Siguen pendientes la ejecución programada vencida y la conciliación interactiva positiva.

Los registros están en `build/m5-closure`. Las interrupciones reales se probaron en un ejecutable firmado con el mismo código de transacción y custodia. El punto de terminación se elige de forma determinista en la instalación aislada. La autenticación real es independiente del mecanismo de interrupción.

**M5 sigue abierto.** La comprobación firmada en macOS demostró reapertura protegida, exportaciones entera y 2 de 3, y restauración en instalaciones independientes del archivo íntegro y las tres parejas. Para cerrar quedan las interrupciones del proceso, la reparación de elementos Keychain huérfanos y los fallos de destino externo.

## Resultados

| Criterio | Evidencia y estado |
|---|---|
| Firma y aislamiento | Se verificaron la app final y las variantes QA con el perfil macOS de desarrollo autorizado. Los permisos efectivos incluyen App Sandbox, el grupo Keychain aprobado y, en M5, acceso a archivos elegidos y marcadores limitados a la app. Las firmas carecen de permisos IP y depuración. Cada instalación QA tiene directorio y servicio Keychain propios. Las compilaciones M4 y M5 de migración solo comparten la instalación ficticia de migración. |
| Keychain real | La QA original arrancó bloqueada y se desbloqueó mediante macOS. La lectura protegida de la clave de firma para exportar funcionó. El código crea y consulta elementos Data Protection con WhenUnlockedThisDeviceOnly, userPresence y synchronizable=false. Se solicitó autorización física. No se observó de forma independiente el método exacto de cada aviso. La lectura silenciosa real de la clave de firma devolvió -25308 y el control con un elemento ausente indicó que no existía. La cancelación asistida por el propietario devolvió -128 sin entregar bytes de la clave de firma. Queda la reparación de elementos huérfanos. |
| M4 → M5 | M4 firmado guardó dos registros. M5 firmado abrió la bóveda v1, rechazó una frase válida de otra identidad y activó Soberanía con la correcta. Las sondas Swift cubrieron interrupciones de escritura v2. La bóveda migrada reabrió con ambos registros y conservó la nota y los parámetros exactos. Queda interrumpir un proceso firmado. |
| Exportación firmada entera y 2 de 3 | La QA firmada creó un respaldo entero y tres partes sin volver a introducir la frase. Avisó de que compartían carpeta. Los archivos contenían una credencial convencional y un evento. Un respaldo firmado de la bóveda migrada incluyó los dos tipos, la nota, el favorito, la papelera, la revisión actual 3, las anteriores 1 y 2 y cinco eventos. |
| Python independiente | Con denegación IP efectiva del proceso, Python verificó HPKE, identidad, certificado de autor, firmas, bóveda y contenido descifrado del evento. Las tres parejas nativas produjeron exactamente el mismo cifrado. Las exportaciones entera y distribuida tuvieron cifrados distintos y recuperaron el mismo estado. El vector original y la instalación que exportó tenían claves de firma certificadas diferentes. |
| Ledger | Se recuperó el evento incluido en las restauraciones firmadas y con Python independiente. Las negativas Rust/Python cubren firma, orden, duplicación, truncamiento con referencia conocida y permisos. En la app firmada pasaron las tres políticas, el rechazo de frase ajena, la lectura con frase, el favorito, dos renovaciones, la papelera, el respaldo y la cancelación del corte. El corte autorizado de un evento generó un ancla y conservó la continuidad. También se comprobó en la interfaz firmada el alta de un registro ficticio y la restauración desde la papelera con Ledger activo. Se cerró el aviso de borrado definitivo al expirar la sesión y el registro descartable sigue en la papelera. |
| Capacidad | Los indicadores bilingües muestran bytes del estado local, bytes de Ledger y número de eventos. El aviso aparece al 80 % de cualquier límite. La prueba Swift publicó un estado v2 a 64 bytes de 16 MiB, rechazó una escritura mayor y comprobó que se conservó el cifrado anterior byte a byte. El corte autorizado por la frase recuperó espacio y conservó el contenido operativo. |
| Atomicidad y estados parciales | La inyección Swift cubrió antes, durante y después de la sustitución local y escritura externa sin sobrescritura. Una colisión a mitad de lote en la sonda firmada confirmó el primer nombre, conservó el segundo archivo, dejó el tercero sin publicar y volvió a abrir la intención autenticada con Ledger anterior. La app indica qué publicó y dónde se detuvo. La intención persiste con las tres políticas. La sonda firmada terminó mediante SIGKILL después de publicar la primera parte. Un proceso firmado nuevo verificó la parte exacta, la ausencia de las otras, la intención persistida y Ledger anterior. Quedan la reparación de huérfanos y la conciliación completa desde la interfaz. |
| Programación, soportes externos y bloqueo | Se eligió una carpeta local, se publicó un respaldo programado y la configuración persistió al relanzar. Luego se desactivó el programa y se dejó bloqueada la app. Quedan otra ejecución vencida tras reiniciar, los destinos ausentes, revocados, sin espacio o físicos y el bloqueo o suspensión durante cada operación nueva. Se comprobó el estado bloqueado de la interfaz al terminar. No había un volumen extraíble de prueba montado. |
| Alcance offline | Python, las sondas Swift y las pruebas Rust se ejecutaron con denegación IP del proceso. Una sonda firmada con los mismos permisos efectivos constató denegación IPv4 dentro del proceso, consultó el Keychain real y publicó un archivo y tres partes. Autenticó cada pareja y Ledger dentro del App Sandbox. El intento de anidar el perfil de denegación IP externo se detuvo al arrancar. La interfaz firmada se probó por separado. |
| Regresión | Pasaron Rust M1–M4 y M5, 4.875 casos M2 por motor, Chromium/WebKit y 27 vectores congelados de M3, M4 nativo y offline y diez pruebas de interoperabilidad de M5. Coinciden los hashes de los vectores v1 y el HTML aprobado. |
| Revisión | Se contrastaron bytes firmados, contextos HPKE y cabeceras, vinculación de claves, versiones, análisis estricto y rutas de persistencia. Python valida el límite con los bytes UTF-8 firmados del valor de bóveda y se añadió una prueba cruzada del límite. Python autentica también el contenido de cada evento antes de declarar recuperación. La revisión fue local. |

## Restauraciones firmadas independientes

| Entrada | Instalación firmada vacía | Verificación previa | Estado observado | Cierre y reapertura protegida |
|---|---|---|---|---|
| Archivo exportado por QA | `whole` | 1 credencial | 1 credencial y 1 evento | Pasó, credencial visible tras relanzar |
| A+B | `ab` | 1 credencial | 1 credencial y 1 evento | Pasó, credencial visible tras relanzar |
| A+C | `ac` | 1 credencial | 1 credencial y 1 evento | Pasó, credencial visible tras relanzar |
| B+C | `bc` | 1 credencial | 1 credencial y 1 evento | Pasó, credencial visible tras relanzar |

Una sonda firmada de solo lectura autenticó las cuatro bóvedas v2 reales, comparó todos sus registros y eventos con el artefacto firmado y comprobó que las claves públicas de dispositivo eran distintas entre sí y de la instalación exportadora. Las cuatro restauraciones de interfaz usaron el vector convencional. El respaldo firmado más completo se verificó aparte con Python y sus tres revisiones deterministas coincidieron con M3.

El cifrado entero tenía 2.487 bytes y SHA-256 `9de88e82835e12cfd21d3dd609013d71940d0ff74f5d4de88df14e690585e3f6`. Cada parte tenía 2.552 bytes. Cada pareja reconstruyó un cifrado con SHA-256 `0f4d29523f094aade7928fd54809cd43f3d9ce58d618afafd8c859fea92343e1`. Las dos exportaciones usaron encapsulaciones HPKE distintas. Las tres partes fueron coherentes. Los archivos enteros de la carpeta procedían de operaciones separadas. Después de distribuir no apareció un contenedor entero adicional.

El archivo firmado de la bóveda migrada tenía 10.009 bytes, SHA-256 `505e8176ee97c27f8b835342eec58ef3d3421497f019f00200eed5213379b231`. El respaldo automático firmado tras compactar tenía 15.072 bytes.

## Entregables añadidos durante la aceptación

- `apps/macos/Tests/SovereigntyAcceptance.swift` y `tools/build_sovereignty_acceptance.py` reproducen pruebas en un proceso firmado con los permisos originales y registros exclusivamente ficticios.
- `apps/macos/Tests/SovereigntyTests.swift` cubre límite combinado, publicación parcial y compactación autorizada sin autenticación del sistema. `tests/test_sovereign.py` compara entre motores el límite exacto de bytes de la bóveda incluida.
- La app M5 final está en `build/macos-m5/Autarke.app`. Se usaron variantes QA aisladas. Las sondas actuales ejercitaron el código final de publicación parcial y capacidad. Las pruebas firmadas de interfaz usaron la variante QA disponible al ejecutarlas.
- Este registro enlaza las capturas simuladas. La captura real de Soberanía en español se mostró identificada en el chat de aceptación.

## Rendimiento

Tiempo de la función en segundos. La RSS es el pico del proceso en MiB, incluidas las entradas y salidas en memoria. Rust y Python usaron los mismos tamaños sintéticos estructuralmente válidos y comprobaron reconstrucción exacta. La carga simultánea afectó a los tiempos. Cada parte añadió 65 bytes. La prueba sintética no descifró el contenido. Son mediciones de este Mac.

| Motor y operación | 4 KiB | 4 MiB | 64 MiB + 70 bytes |
|---|---:|---:|---:|
| Fragmentar Rust sin FFI | <0,001 s / 1,8 MiB | 0,080 s / 21,9 MiB | 13,701 s / 321,5 MiB |
| Reconstruir Rust sin FFI | 0,001 s / 1,9 MiB | 0,838 s / 28,1 MiB | 48,566 s / 273,6 MiB |
| Fragmentar Python | 0,001 s / 29,5 MiB | 1,068 s / 63,5 MiB | 60,726 s / 464,8 MiB |
| Reconstruir Python | 0,001 s / 29,4 MiB | 0,642 s / 59,8 MiB | 44,019 s / 465,2 MiB |

| Sonda Swift con FFI, archivos y criptografía | 883 bytes | 4.253.773 bytes | 16.697.659 bytes |
|---|---:|---:|---:|
| Exportar | 0,016 s / 7,5 MiB | 0,151 s / 62,9 MiB | 0,559 s / 224,3 MiB |
| Recuperar | 0,002 s / 7,7 MiB | 0,775 s / 52,0 MiB | 3,173 s / 175,0 MiB |

El caso Swift mayor se aproxima al límite local de M4/M5. La sonda utiliza las rutinas reales de publicación y recuperación con claves ficticias aportadas. Queda medir interfaz firmada, avisos del sistema y soportes físicos. Los aproximadamente 929 MiB anteriores incluían dos fragmentaciones, concatenación por ctypes y reconstrucción en un proceso. Esa cifra no era el pico aislado de un algoritmo.

Las mediciones justifican evaluar búferes separados en el puente nativo, hashes sobre vistas de memoria y procesamiento de fragmentos por bloques en el mismo campo. Se pueden estudiar sin cambiar los bytes del formato. Queda medir en Linux y en equipos ARM64 con poca memoria. En esta revisión se conservaron los límites y formatos.

## Ejemplo fallido de gf256

La macro inyecta el ejemplo de documentación de Shamir. El ejemplo importa la implementación predeterminada desde `gf256::shamir::*`, que solo existe con `thread-rng`. La compilación habitual usa un módulo personalizado y no activa esa característica. `rustdoc` mantiene el fallo de compilación de ese ejemplo y 23 éxitos. Con `gf256/thread-rng` pasan los 24. Ese ejemplo usa la implementación predeterminada de la biblioteca. El motor de Autarké usa el campo configurado y cuenta con pruebas cruzadas propias. Se conservaron la dependencia y las características de producción. No se identificó una versión publicada con la plantilla corregida. [Plantilla original](https://docs.rs/crate/gf256/0.3.1/source/templates/shamir.rs) · [Documentación de la característica](https://docs.rs/gf256/0.3.1/gf256/shamir/)

## Evidencias y condiciones de cierre

- [Captura simulada en español](../screenshots/m5-sovereignty-es.png) y [captura simulada en inglés](../screenshots/m5-sovereignty-en.png) del control de capacidad.
- Las evidencias locales de `build/m5-acceptance` incluyen firmas, hashes, auditoría de las cuatro restauraciones, pruebas firmadas offline y de cancelación, publicación parcial, regresiones, mediciones y las dos ejecuciones de rustdoc. El código y la compilación de la sonda se describen en [Compilación macOS](MACOS_BUILD.md).
- Para cerrar faltan interrupciones reales de migración, importación y compactación, reparación explícita de elementos Keychain huérfanos, conciliación de exportaciones parciales en la app firmada y fallos de destino. Si se interrumpe el proceso entre el alta protegida de la clave de firma y la confirmación de v2, la interfaz aún no ofrece una reparación explícita y un reintento puede encontrar el elemento duplicado. La revisión del código no encontró persistencia deliberada de claves privadas soberanas. Quedan fuera las copias del sistema y las garantías sobre memoria transitoria.
