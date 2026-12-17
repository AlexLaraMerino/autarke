# Respaldos y custodia

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Contenido y límites {#contents}

Un `.autarke` M5 contiene el vault operativo (incluidas las contraseñas convencionales vivas, metadatos, notas, papelera y conjuntos de parámetros conservados) y el Ledger cifrado si se incluyó. Excluye contraseñas derivadas, frase, claves privadas, credenciales de firma y preferencias locales como horarios o bookmarks. El sobre usa HPKE, firma del dispositivo certificado y comprobación del manifiesto derivado de la frase. La estructura visible, tamaño y fechas de fichero no son secretos ni prueba de frescura.

El sobre v1 admite texto cifrado de hasta 64 MiB + 16 bytes; la bóveda local v2 admite JSON combinado de hasta 16 MiB. El Ledger tiene límites separados de 4096 eventos y 8 MiB brutos. Una exportación estructuralmente válida puede fallar en un destino local por límites. No renombres ni conviertas formatos para eludirlos. Un archivo interno M4 no es un sobre M5; M5 conserva lectura/migración de M4 con autenticación. Verifica cada copia histórica con herramientas compatibles, controles de fecha y contenidos esperados.

## Creación manual y comprobación {#manual}

1. Desde una instalación M5 de ensayo, autentica y confirma que está habilitada la identidad soberana. Selecciona contenedor completo o tres partes. Decide si incluyes Ledger y elige destinos autorizados. Conserva margen de espacio; las partes casi igualan el tamaño del contenedor cada una.
2. Confirma la publicación y anota nombre, tamaño, fecha y resultado de cada archivo por separado. La escritura no reemplaza archivos existentes. Si informa publicación parcial o conflicto, preserva lo escrito y usa [R14](RECOVERY_GUIDE.md#r14) antes de intentarlo otra vez.
3. Copia a un medio separado, compara SHA-256 con una referencia de confianza y verifica estructura. La suma detecta discrepancias, no identifica por sí sola el origen. Autentica después con frase ficticia en otra instalación vacía o con el CLI M5; comprueba cantidades y fecha. Recupera y reabre en destino separado antes de retirar una versión anterior.
4. Guarda versiones fechadas y separa copia, frase y documentación. Para soportes externos comprueba lectura y permisos; no asumas aprobación de USB físico, que no se ensayó. Ubicaciones independientes reducen pérdida correlacionada, sin eliminar exposición física.

## Distribución 2 de 3 {#shares}

M5 divide el **contenedor cifrado**, nunca la frase. Cada `.autarkepart` tiene identificador público de conjunto, índice, longitud y checksum. Dos índices distintos del mismo conjunto y versión reconstruyen; tres entradas pasan verificación por parejas. La frase sigue siendo necesaria para autenticar y descifrar. Una parte no sustituye al respaldo completo y el checksum no autentica datos frente a un atacante.

Ensayo: crea A, B y C de una bóveda ficticia. Conserva copias intactas y verifica AB, AC y BC por separado. Confirma igual fecha y recuentos en los tres casos. Comprueba que faltando dos partes o combinando una de otro conjunto se detiene el proceso. Distribúyelas en medios y ubicaciones separados según tu riesgo y conserva instrucciones sobre el conjunto correcto sin incluir la frase.

## Programación y comprobación {#schedule}

En Soberanía, abre **Respaldo automático local**, selecciona 1–720 horas y pulsa **Elegir carpeta automática**. El intervalo propuesto es 24 horas. **Desactivar respaldo automático** elimina la programación sin borrar archivos. La programación M5 produce un respaldo completo con historial disponible en una carpeta elegida mediante bookmark local. Funciona con la aplicación abierta, sesión utilizable y autorizaciones del sistema; puede ejecutar uno vencido tras relanzar y desbloquear. No es un servicio en segundo plano con la app cerrada. La prueba firmada del 15 de diciembre comprobó un vencido y el fallo controlado por permiso POSIX de escritura retirado, no la revocación del token de bookmark. Comprueba que se creó y autentica un archivo nuevo; una preferencia guardada no demuestra publicación. Si hay intención pendiente, usa R14.

## Historial y retención {#history}

Un objeto Ledger requiere `frames` (un array de tramas en hex minúsculo). El campo opcional `anchor` puede omitirse o ser `null`; ambas representaciones indican ausencia de ancla. Los lectores compatibles deben aceptar ambas y los escritores pueden emitir cualquiera. Un `anchor` no nulo debe cumplir las validaciones estructurales, de firma y de continuidad vigentes. El respaldo debe conservar el campo superior `ledger`, que puede valer `null`.

El Ledger registra operaciones y referencias, no contraseñas antiguas. No historial es el valor predeterminado; completo requiere optar explícitamente. Limitado acepta 1–3650 días y elimina solo un prefijo continuo con compactación explícita y frase. Cambiar política no elimina por sí solo eventos previos. La compactación no afecta copias anteriores. Antes de decidir, verifica fecha, cabeza de confianza si existe y presencia de historial en la copia. La lectura soberana de eventos requiere la frase.
