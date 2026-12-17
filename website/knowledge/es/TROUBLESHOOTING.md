# Diagnóstico por síntomas

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Preservar primero {#preserve}

Conserva originales, anota versión, plataforma, síntoma y mensaje depurado. Trabaja sobre copias. Borrar la bóveda, restablecer la aplicación o eliminar claves no es un primer paso. Si hay sospecha de exposición consulta [incidentes](INCIDENT_RESPONSE.md).

## D01 · Instalación rechazada {#d01}

- **Causas** · Firma, perfil, plataforma o versión incompatibles
- **Pregunta** · ¿Es build de desarrollo autorizado para este Mac?
- **Comprobación no destructiva** · Verifica versión, tipo de build y firma según MACOS_BUILD.md
- **Procedimiento** · Usa instalación experimental correcta en destino separado
- **Resultado** · Se abre con credenciales de firma válidas y la bóveda anterior sigue intacta
- **Alternativa** · HTML/CLI M3 para derivación
- **Detente si** · Detente si Gatekeeper o macOS rechazan el perfil; no desactives protecciones
- **Referencia** · [GETTING_STARTED.md#scope](GETTING_STARTED.md#scope)

## D02 · Autenticación cancelada o denegada {#d02}

- **Causas** · Bloqueo, contexto no interactivo o cancelación
- **Pregunta** · ¿macOS mostró diálogo? ¿Está bloqueado el equipo?
- **Comprobación no destructiva** · Comprueba estado visible y anota código sin volcados
- **Procedimiento** · Desbloquea el sistema y repite en sesión interactiva confiable
- **Resultado** · Se concede acceso o se conserva el estado bloqueado
- **Alternativa** · Vuelve a una instalación vacía con copia autenticada
- **Detente si** · Detente ante solicitudes inesperadas o denegaciones repetidas
- **Referencia** · [SECURITY_GUIDE.md#local](SECURITY_GUIDE.md#local)

## D03 · Keychain sin ítem o duplicado {#d03}

- **Causas** · Firma no válida, ausencia de ítem o etapa parcial
- **Pregunta** · ¿Existía una etapa de enrolamiento? ¿Qué hito?
- **Comprobación no destructiva** · Identifica versión y si la app ofrece reanudar
- **Procedimiento** · Aplica R13 y, si corresponde, R14 con la misma identidad
- **Resultado** · Coincidencia autenticada o rechazo que preserva datos
- **Alternativa** · R01 en entorno separado con copia válida
- **Detente si** · Detente si el duplicado no es atribuible; no borres ítems
- **Referencia** · [RECOVERY_GUIDE.md#r13](RECOVERY_GUIDE.md#r13)

## D04 · Bloqueo o portapapeles inesperado {#d04}

- **Causas** · Inactividad, suspensión, otro contenido del portapapeles
- **Pregunta** · ¿Hubo bloqueo del sistema? ¿La app aún poseía la copia?
- **Comprobación no destructiva** · Comprueba tiempos y simula solo con texto ficticio
- **Procedimiento** · Autentica tras reabrir y verifica ajustes
- **Resultado** · La app vuelve a desbloquearse; no se presume borrado global
- **Alternativa** · Repite ensayo con una sesión simple
- **Detente si** · Detente si el equipo o gestor del portapapeles es sospechoso
- **Referencia** · [USER_GUIDE.md#maintenance](USER_GUIDE.md#maintenance)

## D05 · Bóveda no abre {#d05}

- **Causas** · Identidad incorrecta, datos dañados, fallo de autorización
- **Pregunta** · ¿Era almacén local o exportación M5?
- **Comprobación no destructiva** · Conserva copias y registra esquema, tamaño y último acceso
- **Procedimiento** · Autentica normalmente y usa R13 o verifica una copia M5 aparte
- **Resultado** · Se abre el estado auténtico o falla sin sustituir el original
- **Alternativa** · R01/R11 según materiales
- **Detente si** · Detente ante formato desconocido o fallo criptográfico
- **Referencia** · [RECOVERY_GUIDE.md#r11](RECOVERY_GUIDE.md#r11)

## D06 · Contraseña derivada distinta {#d06}

- **Causas** · Dominio, www, usuario, revisión, perfil o frase diferentes
- **Pregunta** · ¿Coinciden dominio canónico y bytes de usuario?
- **Comprobación no destructiva** · Lee la vista previa y compara con metadatos conservados offline
- **Procedimiento** · Usa parámetros exactos según R07–R10
- **Resultado** · El vector ficticio reproduce su salida
- **Alternativa** · Recuperación oficial del servicio
- **Detente si** · Detente si el servicio puede bloquear por intentos; no automatices
- **Referencia** · [USER_GUIDE.md#deterministic](USER_GUIDE.md#deterministic)

## D07 · Cambio externo incierto {#d07}

- **Causas** · Interrupción antes de confirmar revisión
- **Pregunta** · ¿El servicio confirmó? ¿Hay sesión legítima para verificar?
- **Comprobación no destructiva** · Preserva revisión previa y candidata, anota momento sin secretos
- **Procedimiento** · Verifica en servicio legítimo antes de confirmar o cancelar
- **Resultado** · Revisión local corresponde al cambio verificado
- **Alternativa** · R09 y recuperación oficial
- **Detente si** · Detente si no puedes distinguir las dos revisiones de forma segura
- **Referencia** · [RECOVERY_GUIDE.md#r09](RECOVERY_GUIDE.md#r09)

## D08 · Archivo truncado o respaldo no corresponde {#d08}

- **Causas** · Fichero inválido, versión distinta, frase incorrecta
- **Pregunta** · ¿Falla lectura estructural o autenticación?
- **Comprobación no destructiva** · Verifica copia, tamaño y checksum conocido
- **Procedimiento** · R11/R12 sobre copia, sin modificar cabeceras
- **Resultado** · Se autentica copia válida o se rechaza sin importarla
- **Alternativa** · Prueba respaldo anterior o par válido
- **Detente si** · Detente si la única opción exige omitir una comprobación
- **Referencia** · [RECOVERY_GUIDE.md#r12](RECOVERY_GUIDE.md#r12)

## D09 · Partes incompatibles {#d09}

- **Causas** · Conjuntos distintos, índice repetido o checksum dañado
- **Pregunta** · ¿Conservas un par del mismo conjunto?
- **Comprobación no destructiva** · Compara identificador e índice sin abrir contenido
- **Procedimiento** · R02/R04 con pares compatibles, luego autentica
- **Resultado** · Contenedor reconstruido y autenticado o rechazo
- **Alternativa** · Contenedor completo o versión anterior
- **Detente si** · Detente si solo existe una parte y no hay contenedor
- **Referencia** · [RECOVERY_GUIDE.md#r02](RECOVERY_GUIDE.md#r02)

## D10 · Sin espacio o permiso de destino {#d10}

- **Causas** · Bookmark inutilizable, ENOSPC, permisos o archivo existente
- **Pregunta** · ¿Cuántos archivos confirmó y existe intención pendiente?
- **Comprobación no destructiva** · Revisa espacio, permiso y nombres sin tocar lo existente
- **Procedimiento** · Resuelve intención según R14; elige destino autorizado y con espacio
- **Resultado** · No se sobrescribe ningún archivo existente; confirmación por salida
- **Alternativa** · Preserva lo escrito y usa otro destino al resolver
- **Detente si** · Detente ante conflicto o estado parcial sin verificar
- **Referencia** · [RECOVERY_GUIDE.md#r14](RECOVERY_GUIDE.md#r14)

## D11 · Horario no produjo archivo {#d11}

- **Causas** · App cerrada, sesión bloqueada, no vencido, permiso o intención pendiente
- **Pregunta** · ¿Hubo desbloqueo autenticado y destino accesible?
- **Comprobación no destructiva** · Comprueba último éxito, fecha real y avisos
- **Procedimiento** · Reabre, autentica y confirma si hay publicación nueva
- **Resultado** · El archivo vencido aparece solo bajo condiciones y se autentica
- **Alternativa** · Respaldo manual controlado tras resolver intención
- **Detente si** · Detente si hay errores de destino o intención conflictiva
- **Referencia** · [BACKUP_GUIDE.md#schedule](BACKUP_GUIDE.md#schedule)

## D12 · Interrupción en migración o importación {#d12}

- **Causas** · Etapa no comprometida, cancelación o cierre del proceso
- **Pregunta** · ¿Puedes reabrir estado anterior y ver etapa atribuible?
- **Comprobación no destructiva** · No elimines candidatos ni claves; localiza el origen original
- **Procedimiento** · R14: reanuda solo la misma operación verificada y autorizada
- **Resultado** · Nuevo estado válido o se mantiene el anterior
- **Alternativa** · R01 en instalación vacía independiente
- **Detente si** · Detente ante firma, clave o etapa no concordante
- **Referencia** · [RECOVERY_GUIDE.md#r14](RECOVERY_GUIDE.md#r14)

## D13 · Ledger ausente o más corto {#d13}

- **Causas** · No incluido, política prospectiva, corte o respaldo antiguo
- **Pregunta** · ¿Qué fecha y cabeza verificable esperas?
- **Comprobación no destructiva** · Compara política y cabeceras con copia de confianza
- **Procedimiento** · Autentica la copia con frase y distingue revisión de operación y Ledger
- **Resultado** · Eventos retenidos autentican o la discrepancia queda documentada
- **Alternativa** · Otra versión autenticada con Ledger incluido
- **Detente si** · Detente ante cabeza inesperada; no compactes como diagnóstico
- **Referencia** · [BACKUP_GUIDE.md#history](BACKUP_GUIDE.md#history)

## D14 · Herramienta de recuperación no inicia {#d14}

- **Causas** · Navegador sin Web Crypto, CLI sin TTY o dependencias M5 ausentes
- **Pregunta** · ¿Estás en M3 o M5? ¿El archivo se abrió localmente?
- **Comprobación no destructiva** · Comprueba SHA-256, --help sin secretos y entorno
- **Procedimiento** · Usa la herramienta de R17 adecuada y el vector ficticio
- **Resultado** · La herramienta funciona sin enviar datos y acepta el formato esperado
- **Alternativa** · Otra implementación verificada compatible
- **Detente si** · Detente si la herramienta exige subir archivos o ignora errores
- **Referencia** · [RECOVERY_GUIDE.md#r17](RECOVERY_GUIDE.md#r17)
