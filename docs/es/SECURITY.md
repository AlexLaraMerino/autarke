# Política de seguridad

## Controles propuestos M6.1 · 15 de diciembre de 2026

M5 mantiene el alcance offline verificado. La autorización del par se vincula a la lista soberana vigente y requiere además consentimiento de comunicaciones para sincronización viva. Las épocas independientes, cortes y revocaciones conocidas persistentes limitan el acceso futuro; las copias anteriores pueden sobrevivir. Network requiere aprobación expresa y controles medidos de interfaz y rutas. Offline conserva la denegación de red del sistema. [Protocolo](NETWORK_PROTOCOL.md) · [Amenazas y límites](NETWORK_THREAT_MODEL.md).

## Material histórico

**Estado M4 — 2026-12-13:** aceptación experimental superada en el Mac registrado, solo datos ficticios. Véase [evidencia real/simulada](M4_ACCEPTANCE.md). Sin autorizar producción, publicación ni M5.

[English](../../SECURITY.md) · [Índice](README.md)

Estado: M4 aceptado experimentalmente · Actualizado: 2026-12-13

## Versiones soportadas y garantías verificadas

No existe versión de producción soportada ni garantía general de seguridad. M1 está aprobado por el propietario; M2 tiene implementaciones experimentales Rust/Python y pruebas offline superadas en [Pruebas](TESTING.md). Revisión local y coincidencia entre lenguajes no son auditoría independiente. Usar solo identidades ficticias y datos públicos. Los adaptadores exponen deliberadamente entropía, PRK, claves y contraseñas bajo `--public-test-vectors`; no son herramientas de recuperación de producción, no borran memoria de forma segura y nunca deben recibir raíces reales.

## Requisitos de desarrollo

- Usar bibliotecas criptográficas mantenidas y aleatoriedad del sistema, nunca primitivas propias ni construcciones HPKE manuales.
- No persistir ni registrar frases, entropía, PRK, claves privadas soberanas ni contraseñas deterministas. Informes y datos de prueba solo contendrán información ficticia pública.
- Reducir duración y copias de secretos; limpiar buffers cuando sea posible. Los entornos gestionados, swap, volcados, copias y sistemas comprometidos impiden garantizar el borrado absoluto de memoria.
- Vincular secretos operativos a controles locales del sistema. Validar almacenamiento real en Keychain, grupos de acceso, exclusión de sincronización en la nube y bloqueo en macOS antes de afirmar protección. La biometría es un control local del sistema, no entropía raíz adicional.
- Autenticar antes de utilizar texto descifrado; limitar todas las importaciones y rechazar versiones desconocidas. Escribir cambios atómicamente y conservar un estado recuperable tras interrupciones.
- Revisar unicidad de nonces AES-GCM por clave, incluidas restauraciones y varios dispositivos. Las firmas requieren comprobar certificados y revocaciones; cifrar no basta.
- Sin telemetría, analítica, fuentes remotas, CDNs, consultas online de dominios ni comprobaciones de actualización obligatorias. Probar sin red. Documentar aparte las descargas durante compilación y dependencias de distribución.

## Fronteras de permisos

Ordinario: consultar, generar y editar credenciales. Sensible: rotar, resolver conflictos, eliminar y confirmar cambios delicados; se propone confirmación o reautenticación local. Soberano: autorizar o revocar dispositivos, leer historial soberano, descifrar respaldos soberanos y gestionar identidades; exige introducir nuevamente la frase y claves privadas transitorias.

Un dispositivo autorizado comprometido puede falsificar operaciones ordinarias y observar credenciales. Una confirmación de interfaz no es una defensa criptográfica frente al malware. Un dispositivo también conoce el historial que observó o retuvo durante su uso; cifrarlo como soberano no borra ese conocimiento.

## Comunicar una vulnerabilidad

Comunica las vulnerabilidades de forma privada al contacto oficial de seguridad de Autarké Project en [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com). Mantén los detalles de las vulnerabilidades fuera de GitHub Issues. Describe la versión afectada, el impacto y los pasos de reproducción con datos ficticios. Mantén fuera del informe las frases semilla reales, las claves y otros secretos. El proyecto no se compromete a un plazo de respuesta ni ofrece recompensas.

El autor y el registrador de Git usan una identidad `noreply` de GitHub para proteger su privacidad. Usa el buzón de seguridad indicado arriba para comunicar vulnerabilidades.

## Condiciones de publicación

Exigir bytes del protocolo revisados, vectores independientes coincidentes, pruebas negativas, revisión de dependencias y licencias, ensayo offline de recuperación, pruebas del ciclo de claves y avisos bilingües. La revisión de seguridad independiente es un requisito separado antes de presentar el producto como apto para credenciales reales. Superar pruebas no equivale a auditoría. Véanse [Modelo de amenazas](THREAT_MODEL.md) y [Riesgos](RISKS.md).

## Defensas y límites de recuperación local M3

Abrir `recovery.html` como archivo local, no alojado, y solo con datos públicos ficticios en esta fase. Todos los recursos están incluidos. Se desactiva recuperación si falla Web Crypto o integridad del diccionario. La clave HMAC no exportable solo se usa durante la recuperación transitoria. El HTML no tiene diagnóstico/trazas, almacenamiento, registros de consola, importaciones remotas, fetch ni telemetría. La frase es visible al introducirla; extensiones y servicios de entrada del sistema/navegador quedan fuera de control. Desactivar autocompletado/corrección/ortografía son indicaciones, no garantías de que todo software las respete.

Tras charset, el primer elemento relevante de cabecera es meta CSP restrictiva. Se deniegan default-src, connect-src, imágenes/fuentes/multimedia, objetos/marcos/workers/manifest, URL base y acciones de formulario; JS/CSS incluidos exigen SHA-256 exactos, sin unsafe-inline/eval. Navegadores reales bloquearon scripts/estilos no autorizados, imágenes, fetch, base y formularios, y rechazaron script alterado con hash sin cambiar. Meta no proporciona todas las protecciones de cabeceras HTTP, especialmente frame-ancestors. Véase [MDN CSP](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Content-Security-Policy). Una copia maliciosa puede cambiar CSP y checksum; procedencia confiable y revisión independiente siguen siendo esenciales.

Limpiar vacía valores DOM e invalida resultados pendientes. La frase se vacía al enviar; contraseña oculta inicialmente, ocultación automática a 30 segundos, y limpieza al ocultar/salir/restaurar página o tras dos minutos sin interacción. Sobrescribir buffers y descartar referencias no prueba borrado de cadenas gestionadas, CryptoKeys nativas, cachés, snapshots, swap o volcados. Los eventos pueden no ejecutarse tras fallos. Las áreas de texto permiten rechazar saltos pegados prohibidos en vez de eliminarlos silenciosamente.

El portapapeles solo se escribe con copiar/vaciar explícitos; sin lecturas ni vaciado automático por temporizador. El navegador puede denegar copiar desde archivos o pedir permiso; se puede mostrar/seleccionar/copiar manualmente. Vaciar sobrescribe el contenido actual, incluido lo copiado después, y no borra historiales, gestores ni copias sincronizadas. Ambos idiomas muestran los límites. Los requisitos varían por navegador: [MDN portapapeles](https://developer.mozilla.org/en-US/docs/Web/API/Clipboard/writeText).

La terminal rechaza uso sin TTY, argumentos secretos y opciones de trazas, oculta frase/usuario, exige revelado explícito y no muestra tracebacks con entradas. Su biblioteca devuelve solo contraseña y parámetros. Tras revelar, grabaciones e historial de pantalla quedan fuera de control. No se garantiza borrar buffers inmutables Python. Una línea por respuesta; pegar varias líneas no está soportado y vaciar entrada pendiente es solo mejor esfuerzo. Estos controles no acreditan preparación para producción ni auditoría.

## Custodia real M4 y límites

Aceptación experimental el 2026-12-13 no permite credenciales reales ni publicación. DP Keychain utiliza WhenUnlockedThisDeviceOnly/userPresence y synchronizable=false; sin claves antiguas/en claro ni alternativa débil. Superados acceso firmado, contraseña/Touch ID, denegación sin interacción, cancelación, reapertura, reparación y eliminación autenticada. [Evidencia acotada](M4_ACCEPTANCE.md).

Solo Password/Vault keys persistidas en custodia del sistema. Tras autorización son legibles por el proceso; no se afirman inextraíbles ni guardadas directamente en Secure Enclave. Dispositivo comprometido o aplicación/HTML manipulados exponen la identidad. Revisión, cifrado real y búsqueda acotada en logs no detectaron persistencia clara de frase/contraseñas ficticias conocidas; no prueba ausencia en todos los artefactos del sistema.

Bloquear descarta estado/resultados/contextos e invalida tareas. Buffers Rust se limpian al liberar explícitamente; Data/cadenas/COW Swift, bibliotecas/sistema, swap, fallos, capturas e historiales impiden garantizar borrado físico. El portapapeles solo se borra si sigue siendo propio. Superadas pantalla/suspensión e inactividad reducida reales y revisión limitada VoiceOver asistida por propietario; no es certificación completa ni auditoría independiente.

Se deja aplicación bloqueada con identidad pública ficticia vacía usada para cancelar eliminación, ajustes ES/300 segundos inactividad/30 portapapeles. Captura cifrada QA/logs en build/acceptance excluido; purgar no borra copias antiguas. No convertir esta identidad pública en uso real.

## Separación de claves y exposición en M5

La custodia operativa y la firma de dispositivo usan Data Protection Keychain con WhenUnlockedThisDeviceOnly, userPresence y elementos no sincronizables. La frase y las claves privadas soberanas se usan dentro de cada operación. Limpiar campos y poner a cero búferes seleccionados reduce su vida útil. Algunas copias en Swift, Python y bibliotecas nativas pueden persistir hasta que se recupere la memoria. Un dispositivo desbloqueado o comprometido puede observar su bóveda operativa y firmar con su clave certificada. Consulta la [matriz de permisos](SOVEREIGN_BACKUP_FORMAT.md) y el [modelo de amenazas](THREAT_MODEL.md).

## Revisión de aceptación M5

Las cuatro restauraciones QA usan servicios Keychain separados con el control de acceso aprobado. Un lector independiente autenticó los artefactos firmados del registro de aceptación. La interfaz ordinaria no revela material privado soberano y la revisión del código no encontró persistencia deliberada. Quedan fuera las copias del sistema y la memoria transitoria. Python comprueba el límite de bóveda sobre los bytes UTF-8 firmados. [Evidencia de aceptación](M5_ACCEPTANCE.md).

## Reparación tras un alta interrumpida

El archivo v2 preparado usa el cifrado existente de la bóveda y contiene un manifiesto y certificado públicos. Tras el alta, la clave privada de firma queda protegida en Keychain. Antes de publicar, la reparación comprueba la bóveda o respaldo, las claves operativas y la clave pública de firma. Las claves que no se puedan atribuir permanecen protegidas. La reparación conserva formatos y controles de acceso.
