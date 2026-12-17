# Respuesta ante incidentes

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Primeras decisiones {#triage}

Deja de operar en un entorno sospechoso. Preserva originales y fechas, evita cambios irreversibles mientras existan dudas y limita el diagnóstico a versión, plataforma, síntoma, pasos con datos ficticios y clase de material. Comunica vulnerabilidades en privado a [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com), manteniendo detalles sensibles fuera de GitHub Issues. Para orientación general: [NIST SP 800-61 Rev. 3](https://csrc.nist.gov/pubs/sp/800/61/r3/final).

## I01 · Exposición de la frase {#i01}

Señal: palabras vistas, copiadas o enviadas fuera del entorno controlado. Aísla la fuente y establece una identidad independiente en un entorno confiable. Conserva acceso al almacén anterior mientras migras las entradas y cambias credenciales en los servicios, empezando por canales de recuperación y cuentas críticas. Evita reutilizar frase o respaldos como nueva identidad. Diagnóstico: momento, dispositivo y clases de material, nunca palabras. La nueva identidad no revoca copias antiguas ni recupera secreto de la frase. Busca ayuda si hay accesos desconocidos o servicios críticos fuera de control.

## I02 · Robo con dispositivo bloqueado {#i02}

Señal: equipo sustraído en estado bloqueado o último estado desconocido. Confirma última sesión y protege cuentas críticas desde otro equipo. No presupongas que Touch ID, Keychain o cifrado eliminan todo riesgo ni que exista revocación Autarké remota. Diagnóstico: estado de bloqueo, versión y copia disponible. Recupera mediante R01/R02 y revisa accesos externos. Busca apoyo si el estado era incierto o contenía otra copia de la frase.

## I03 · Robo con dispositivo desbloqueado {#i03}

Señal: sesión activa, resultados visibles o aplicaciones abiertas al perder control físico. Trata datos y sesiones accesibles como posiblemente expuestos; revoca sesiones externas y rota credenciales desde un entorno confiable. Evita confiar en que el temporizador actuó. Diagnóstico: ventana temporal, sesión, portapapeles y material abierto sin transcribir valores. Restaura después en otro equipo. Busca ayuda ante transacciones o cuentas sensibles afectadas.

## I04 · Posible malware {#i04}

Señal: instalación inesperada, extensiones desconocidas o accesos no reconocidos. Suspende operaciones sensibles y preserva información mínima para diagnóstico según tu plan. Evita introducir frase, desbloquear la bóveda o cambiar contraseñas en el equipo sospechoso. Registra versión, síntoma y periodo; recupera con copias verificadas en un entorno confiable y rota lo expuesto. Escala si el alcance o la persistencia no pueden delimitarse.

## I05 · Contraseña individual expuesta {#i05}

Señal: contraseña copiada a canal indebido o alerta del servicio. Cambia la contraseña y revoca sesiones allí desde equipo confiable. Si es determinista, prepara y confirma la revisión solo tras verificar el cambio externo. Evita tratar una contraseña única como prueba de exposición de la raíz, ni reutilizarla. Diagnóstico: servicio con alias, tipo de entrada y última revisión confirmada. Si hubo reutilización o acceso no autorizado, amplía el alcance y busca ayuda si el servicio impide recuperar acceso.

## I06 · Clave sectorial expuesta {#i06}

Señal: aviso fiable de exportación, memoria o trazas. Aísla el origen e identifica solo el sector. Password permite derivar con parámetros; Vault permite abrir bóvedas compatibles con sus datos; Backup abre sobres y puede entregar Ledger aún cifrado; History abre eventos; Authority en M5 permite certificar y firmar manifiestos o cortes; Device permite firmas dentro de su certificado; Sync y Discovery son materiales de diseños futuros, sin operación de red aprobada. Evita inferir acceso a otros sectores o revocación implementada. Migra identidad y rota lo afectado según el caso. Busca examen especializado si la clase no se puede confirmar o afecta a Authority.

## I07 · Robo de contenedor cifrado {#i07}

Señal: falta una copia o aparece una descarga no autorizada. Identifica versiones y si frase o clave Backup pudieron quedar expuestas. Conserva otra copia, comprueba recuperación y vigila cuentas. No subas el respaldo para inspección. Diagnóstico: formato, fecha y si incluía Ledger; los metadatos externos pueden ser visibles. Si se alcanzó la frase trata según I01, y si hay duda de clave aplica I06. La sustitución no elimina la copia robada.

## I08 · Robo de parte M5 {#i08}

Señal: una o varias partes no controladas. Identifica número e identificadores sin compartir datos. Una parte no reconstruye; dos compatibles reconstruyen solo el contenedor. Con frase expuesta, dos partes o contenedor completo aumentan el alcance. Verifica los pares restantes y genera un conjunto nuevo de ensayo sin mezclar versiones. Evita publicar partes o asumir que cambiar de conjunto invalida copias robadas. Busca ayuda si también falta la frase, solo queda una parte o no sabes cuántas salieron.

## I09 · Manipulación de respaldos {#i09}

Señal: digest distinto, versión anterior inesperada o fallo de autenticación. Conserva original, usa copias y compara con una suma o cabeza de confianza conservada por separado. Haz verificaciones estructural y criptográfica. Evita eludir checks o descartar versiones. Un respaldo antiguo válido puede pasar si no tienes referencia de frescura; fecha declarada no demuestra actualidad. R11 cubre alternativas. Escala si una alteración afecta tu única vía de recuperación.

## I10 · Vulnerabilidad de dependencia {#i10}

Señal: aviso verificable del proveedor o reporte privado. Comprueba versión del lockfile, plataforma, características y alcance antes de cambiar. Preserva copia, aplica cambios solo desde origen confiable y repite pruebas ficticias. Evita instalar una rama aleatoria o divulgar detalles en un issue. Registra versión y síntoma sin registros completos. Contacta al responsable privado si afecta un uso real o no tienes parche verificado.

## I11 · Secreto compartido con un LLM {#i11}

Señal: frase, clave o password enviada en diálogo, archivo, OCR o registro. Detén intercambios, no repitas el secreto ni envíes material adicional. Comprueba el tipo de dato sin copiarlo: frase I01, clave I06, contraseña I05. El borrado de conversación no garantiza eliminación de copias, telemetría o respaldos. Conserva solo contexto no sensible y escala ante alcance incierto o exposición crítica.

## I12 · Desaparición del proveedor {#i12}

Señal: web, repositorio o aplicación deja de mantenerse. Usa la versión y hashes que conservaste, consulta portabilidad y ensaya vectores antes de confiar en una herramienta alternativa. Evita páginas que piden secretos o se anuncian como sustituto sin comprobación. Diagnóstico: identificador de versión, interfaz y formatos. Mantén originales y busca asistencia especializada si ningún lector compatible verifica.
