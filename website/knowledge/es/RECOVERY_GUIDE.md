# Guía de recuperación

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Decidir antes de tocar el almacén {#triage}

Solo ensayos ficticios. Primero copia materiales y conserva la instalación accesible. Si hay indicios de compromiso, pasa a [incidentes](INCIDENT_RESPONSE.md). Si tienes frase y archivo completo, ve a [R01](#r01); si tienes partes, comprueba [R02–R04](#r02); si tienes frase y parámetros solamente, [R07](#r07). Sin frase, separa [dispositivo operativo](#r05) de [dispositivo perdido](#r06). Ante error de archivo, usa [R11](#r11); para Keychain o transacciones, [R13–R14](#r13). La [matriz](RECOVERY_MATRIX.md) cruza materiales con resultados. Trabaja sobre copias, restaura en destino aparte y no uses la única bóveda para experimentar. Estructura válida no es restauración autenticada.

## R01 · Equipo perdido, respaldo completo {#r01}

Con frase correspondiente y .autarke, trabaja sobre copia en un Mac experimental vacío. Verifica, revisa fecha y cantidades, vuelve a introducir frase y autoriza restauración. Reabre y comprueba entradas e historial incluido. Se enrola otra clave de dispositivo. Detente si hay una bóveda previa o falla autenticación.

## R02 · Equipo perdido, dos partes {#r02}

Reúne dos .autarkepart con igual conjunto y distintos índices. Reconstruye y autentica con la frase; sigue R01 tras verificar. Si proporcionas tres, todas las parejas deben coincidir. Detente ante parte extranjera, repetida o dañada.

## R03 · Pérdida de una parte {#r03}

Conserva las otras dos. Verifica el par y autentica con la frase. Desde una instalación recuperada u operativa, crea un respaldo y conjunto nuevos y ensaya sus pares antes de retirar versiones anteriores. No mezcles las nuevas partes con las antiguas.

## R04 · Pérdida de dos partes {#r04}

Una sola parte no reconstruye. Busca otra parte compatible, el contenedor completo, un respaldo anterior o un dispositivo autorizado. Incluso con frase, detente si solo existe una parte. Si conoces parámetros deterministas, ve a R07.

## R05 · Frase perdida, dispositivo operativo {#r05}

Preserva el acceso y la bóveda. Autentica normalmente y usa solo la visualización local autorizada de entradas disponibles. Puedes preparar una migración manual a una identidad nueva en una instalación separada, probada y sin borrar la antigua. Revisa y cambia credenciales en los servicios legítimos cuando corresponda. M5 ya habilitado puede producir un respaldo dirigido a la identidad anterior, que seguirá requiriendo su frase. Restaurar, certificar otro dispositivo, leer historial soberano y autorizar cortes requieren la frase correspondiente. No extraigas claves protegidas ni prometas recuperar las palabras.

## R06 · Frase y dispositivo perdidos {#r06}

Sin frase ni dispositivo utilizable, los respaldos M5 no habilitan acceso. Busca copias independientes legítimas o recupera cuentas mediante el proveedor del servicio. No pagues ni entregues materiales a quien prometa descifrar sin las precondiciones.

## R07 · Frase disponible, sin respaldo {#r07}

Con dominio canónico, usuario UTF-8 exacto, revisión y perfil por entrada, deriva localmente usando R17. Solo recuperas contraseñas deterministas identificables. No reaparecen la lista, contraseñas convencionales, historial, notas ni configuración. Si faltan parámetros, ve a R09/R10.

## R08 · Contraseña convencional perdida {#r08}

Busca la entrada en una bóveda operativa, papelera o copia autenticada que la contenga. Verifica fecha y registro sin sobrescribir la bóveda actual. Si no queda copia, solo queda recuperación/cambio por el servicio: la frase y el Ledger no regeneran la contraseña.

## R09 · Revisión desconocida {#r09}

Consulta parámetros históricos cifrados, un respaldo fechado o un registro propio no sensible. Distingue revisión local y cambio realmente confirmado en el servicio. Compara posibles parámetros de forma offline con un resultado conocido y autorizado. Si no puedes identificarlo, usa el canal oficial del servicio y evita intentos automatizados o repetidos.

## R10 · Dominio o usuario desconocido {#r10}

Busca el dominio canónico y usuario de derivación en una bóveda o metadatos conservados, no solo en campos de presentación. Respeta bytes, espacios, puertos y subdominio. Identifica el usuario con documentación local autorizada o la cuenta propia. Si queda ambiguo, no adivines en sitios activos.

## R11 · Respaldo dañado {#r11}

Preserva el original y apunta tamaño y fecha. Examina copia y verifica contra una suma confiable si existe. Luego verifica estructura y autenticación con la herramienta compatible. Prueba otras copias o pares válidos. Detente ante límites, truncamiento o fallo de autenticación; no edites cabeceras, rechaces verificaciones ni prometas reparación.

## R12 · Frase y respaldo no coinciden {#r12}

Conserva ambos materiales. Revisa versión, conjunto, error y fecha sin publicar contenido. Confirma la frase de la identidad correcta en la herramienta local conocida. Fallo de coincidencia, AEAD o esquema impide restaurar. No reemplaces una bóveda ni descartes un respaldo automáticamente.

## R13 · Fallo de Keychain {#r13}

Distingue cancelación, sesión bloqueada, firma/entitlement incorrectos e ítems ausentes. En M4 la reparación desde frase primero autentica la bóveda existente; detente si la frase no concuerda. En M5 una etapa atribuible admite reanudar enrolamiento (R14). Si falta acceso y hay respaldo apto, usa instalación vacía separada. No borres ítems, no fuerces acceso ni declares reparable un duplicado no atribuible.

## R14 · Interrupción crítica {#r14}

Bloquea si procede y conserva bóveda, etapa y archivos confirmados. Al reabrir autentica y verifica el último estado comprometido. M4 conserva el anterior si no se reemplazó el archivo; si hubo reemplazo, vuelve a abrir para comprobar el estado. En M5 repite la migración original o verifica el respaldo original y elige reanudar el enrolamiento si se ofrece; vuelve a introducir frase y autoriza macOS. Una etapa y entradas protegidas deben corresponder. Para exportación parcial, reselecciona todos los archivos esperados y confirma solo si los digests coinciden. Otra opción es registrar interrupción con frase y autenticación; no elimina archivos externos. Detente ante un duplicado no atribuible, conflicto o copia incompleta.

## R15 · Desaparición del proyecto {#r15}

Usa las copias ya conservadas de especificaciones, herramientas, dependencias, licencias y vectores. Comprueba procedencia con una referencia independiente y reproduce primero un vector ficticio. Separa HTML/CLI M3 de la recuperación M5. Sin componentes compatibles, conserva los originales y consulta DATA_PORTABILITY antes de intentar conversiones.

## R16 · Sistema incompatible {#r16}

Prueba el HTML M3 en un navegador verificado con Web Crypto y el CLI en terminal preparada; para M5 usa la referencia Python con dependencias fijadas en un entorno compatible verificado. Rust es motor/referencia en fuente, no cliente gráfico. No presupongas una app Windows, Linux o móvil ni una restauración nativa desde Python.

## R17 · Recuperación sin app oficial {#r17}

M3: abre el recovery.html verificado con file:// en un navegador confiable offline, introduce solo el vector ficticio con parámetros exactos y compara. También puedes ejecutar python3 recovery_cli.py --lang es desde la raíz en un TTY; usa el vector de prueba y revisa la vista canónica. Enter tras el resultado lo descarta; MOSTRAR lo presenta en la terminal. M5: desde una raíz con dependencias preparadas, ejecuta build/m5-python/bin/python sovereign_recovery_cli.py --lang es en un TTY. Introduce 1, 2 o 3 rutas de fixture y después la frase ficticia; verifica fecha y cantidades. Enter sin MOSTRAR evita mostrar JSON. La herramienta verifica y puede mostrar datos, pero no restaura un almacén nativo ni escribe un export. Python y Rust tienen referencias ejecutables según TESTING.md. El HTML M3 no abre .autarke ni interpreta .autarkepart. Detente si el entorno, la versión, la estructura o la autenticación no coinciden.

## Evidencia {#evidence}

Contrasta `SOVEREIGN_RECOVERY.md`, `M4_ACCEPTANCE.md`, `M5_ACCEPTANCE.md` y `TESTING.md` del árbol fuente. La sección interactiva del 15-12-2026 prevalece sobre notas históricas pendientes. [Respaldos](BACKUP_GUIDE.md) · [Estado](FEATURE_STATUS.md).
