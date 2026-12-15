# Riesgos conocidos

## Riesgos residuales M6.1 · 15 de diciembre de 2026

Una partición puede ocultar revocaciones recientes y una restauración nueva carecer de referencia reciente confiable. Una instalación autorizada comprometida puede conservar credenciales; cambiar época no cambia contraseñas de servicios. Rutas P2P, metadatos de Bonjour y permisos en segundo plano son condiciones de evidencia. Los eventos operativos contienen valores sensibles hasta el corte acotado y sobreviven copias antiguas. Los límites propuestos detienen escrituras compartidas si quedan cambios sin resolver. [Modelo de amenazas](NETWORK_THREAT_MODEL.md) · [Decisiones para revisión](DECISIONS.md#decisiones-de-revisión-m61).

## Material histórico

**Estado M4 — 2026-12-13:** aceptación experimental superada en el Mac registrado, solo datos ficticios. Véase [evidencia real/simulada](M4_ACCEPTANCE.md). Sin autorizar producción, publicación ni M5.

[English](../../RISKS.md) · [Índice](README.md)

Estado: M4 aceptado experimentalmente · Actualizado: 2026-12-13

Son riesgos conocidos del diseño, no una lista completa ni prueba de mitigaciones implementadas. No hay producto auditado. No utilizar credenciales reales en esta fase.

| Riesgo | Consecuencia y mitigación prevista o límite |
| --- | --- |
| Pérdida de la frase | No existe servicio de restablecimiento. Perder todo el material de recuperación puede ser irreversible; conservar copias offline separadas y ensayar con datos ficticios. |
| Robo de la frase | El atacante puede reconstruir la identidad, derivar contraseñas con parámetros conocidos y ejercer autoridad soberana. Revocar dispositivos no basta; migrar identidad y cambiar contraseñas manualmente en los servicios. No reutilizar frases de wallets. |
| Extracción de claves operativas | Password Key expone contraseñas derivables con parámetros conocidos; Vault Key expone la bóveda. La separación no revoca claves robadas ni impide adivinar metadatos comunes. |
| Malware y dispositivos comprometidos | El malware puede leer secretos mostrados, capturar la frase, abusar de claves desbloqueadas y falsificar cambios autorizados. Funcionar offline y la biometría no reparan un dispositivo comprometido. |
| Errores de normalización | Otro dominio, mapeo Unicode o parser genera otra contraseña. Conservar entradas originales y canónicas y versión explícita. Los dominios visualmente similares pueden seguir siendo phishing. |
| Pérdida de metadatos | La frase no enumera cuentas, usuarios, revisiones ni perfiles. Las contraseñas aleatorias y notas no se regeneran. Conservar respaldos cifrados y parámetros. |
| Revisión o perfil incorrecto | Una contraseña válida pero equivocada puede bloquear la cuenta. Rotar en Autarké no cambia el servicio; registrar la finalización manual y conservar los parámetros antiguos necesarios. |
| Conflictos de sincronización | Rotaciones o ediciones concurrentes pueden divergir. Mostrar conflictos y exigir resolución explícita; nunca elegir silenciosamente una contraseña por fecha. |
| Rollback | Puede reproducirse una bóveda antigua auténtica o un prefijo firmado. Los puntos de control locales confiables y la comparación entre dispositivos detectan algunos casos; una restauración offline nueva no tiene garantía de conocer el estado más reciente. |
| Ocultación de registros | Un dispositivo o proveedor puede omitir operaciones, incluidas revocaciones. Las firmas y un DAG no prueban la existencia de datos nunca vistos. No se garantiza disponibilidad ni completitud global. |
| Límites de revocación | Revocar no borra secretos extraídos ni invalida contraseñas externas. Un dispositivo aislado puede desconocer la revocación. Quien tenga la frase conserva autoridad soberana. |
| Copias históricas | Los registros eliminados pueden persistir en exportaciones, snapshots, almacenamiento flash u otros dispositivos. Destruir claves solo ayuda si no quedan copias utilizables; no se garantiza borrado físico seguro. |
| Proveedores externos | El almacenamiento opcional puede perder, reproducir u ocultar archivos y revelar tamaños y tiempos aunque estén cifrados. No debe ser necesario para recuperar. |
| Distribución y actualizaciones | Binarios, dependencias o HTML de recuperación manipulados pueden robar la frase. Verificar procedencia y firmas confiables cuando existan; la propia infraestructura de verificación puede fallar. |
| Fallos criptográficos | Un fallo de biblioteca, mala aleatoriedad, nonce GCM repetido, codificación ambigua o generador sesgado puede romper la protección. Las primitivas consolidadas no validan su composición. |
| Computación cuántica | Ordenadores cuánticos suficientemente capaces amenazan Ed25519/X25519 y contenedores asimétricos de larga duración. Migrar después no deshace la captura y posterior descifrado de datos. El trabajo poscuántico queda aplazado. |
| Ausencia de auditoría independiente | La revisión de diseño y dos implementaciones coincidentes pueden compartir errores. No existe certificación ni resistencia demostrada a atacantes sofisticados. |
| Políticas débiles del destino | Un PIN de seis dígitos tiene un millón de posibilidades; las restricciones y la falta de límites de intentos reducen la resistencia práctica. Una contraseña larga no hace seguro un servicio débil. |
| Memoria, portapapeles y autocompletado | Los secretos pueden filtrarse por historial del portapapeles, capturas, memoria u origen mal autorizado. Limpiar es un esfuerzo limitado; dominio de derivación y origen de autocompletado necesitan controles separados. |
| Respaldos e historial soberano | Un dispositivo ordinario ve los datos al crearlos. El cifrado público puede restringir lecturas posteriores, pero no hacer que el autor olvide ni impedir copias deliberadas. |
| Compatibilidad permanente | Conservar formatos vulnerables puede conservar vulnerabilidades. Mantener recuperación antigua explícita y advertencias; no usar silenciosamente versiones inseguras para datos nuevos. |

## Hechos de recuperación

Una contraseña requiere identidad, dominio, usuario, revisión, perfil y versiones exactas de protocolo y normalización. Una bóveda completa exige un archivo cifrado compatible e intacto además de la frase. El material raíz no reconstruye datos que nunca se derivaron de él de forma determinista.

## Elecciones operativas pendientes

Medios y retención de respaldos, manejo de la frase, revisión independiente, confianza en dispositivos y procedencia necesitan procedimientos concretos antes de publicar. Véase [Decisiones](DECISIONS.md). Ningún sistema puede prometer recuperación si se pierden simultáneamente claves, archivos y metadatos.

## Límites adicionales de recuperación M3

- **Autenticidad del archivo:** hashes CSP y checksum del diccionario detectan algunas alteraciones parciales o accidentales; no autentican un HTML sustituido por completo. Un atacante puede cambiar política, código y checksums. El dominio oficial es `autarkeproject.org` (adquisición indicada por el propietario: 2026-12-10); no hay web ni distribución firmada confiable publicada. El nombre o un checksum junto al mismo archivo no confiable no son prueba.
- **Exposición de navegador/terminal:** la frase es visible en HTML hasta enviar. Selección de texto, accesibilidad, capturas, extensiones, métodos de entrada, gestores, grabaciones de terminal y memoria del sistema pueden observar datos. Modo privado y autocomplete-off no son garantías. No puede demostrarse borrado de memoria gestionada/nativa ni copias de sesiones fallidas.
- **Portapapeles:** copiar entrega explícitamente la contraseña al sistema. Historial, gestores y sincronización pueden conservarla. Limpiar campos no limpia portapapeles; vaciar explícitamente sobrescribe lo actual y puede eliminar contenido más reciente. No se promete borrado histórico.
- **Compatibilidad y limpieza:** Web Crypto/portapapeles locales dependen del navegador; sin criptografía se bloquea recuperación. Safari nativo recibió una comprobación limitada, no certificación automatizada completa. Playwright Firefox no arrancó en este entorno y queda sin verificar. Temporizadores/eventos pueden retrasarse u omitirse. Las respuestas de terminal, incluida frase, deben ocupar una línea; pegar varias líneas no está soportado. No se deducen parámetros olvidados.

M3 no autoriza secretos reales ni publicación. Superar el corpus no elimina riesgos de raíz comprometida, distribución, memoria ni falta de auditoría independiente.

## Riesgos M4 tras aceptación experimental

- Custodia/autenticación reales superadas en Mac, firma/perfil y sistema registrados. Repetir al cambiar firma, sistema o canal; sin garantía general ni claves inextraíbles.
- Perder claves/archivo/metadatos puede perder contraseñas convencionales/notas. Frase sola no las reconstruye; no existe respaldo M5.
- GCM detecta manipulación, no rollback auténtico. Claves/archivo no son transacción única; puede requerirse frase para reparar. Purgar deja posibles copias, incluida captura QA ficticia cifrada conservada.
- Limpieza de memoria de mejor esfuerzo. Proceso comprometido, swap/fallos, capturas, historial y accesibilidad pueden exponer datos desbloqueados. Logs acotados y VoiceOver limitado.
- Sin prueba completa de corte físico, reinicio del sistema, macOS anteriores/Intel ni accesibilidad amplia. Persisten límites históricos Firefox/Safari nativo para recuperación.
- Sin notarización/publicación ni licencia propia. Pendientes recurso original del centauro y revisión independiente. Solo uso ficticio; identidad pública vacía conservada nunca debe contener credenciales reales.

## Riesgos adicionales de M5

Carpetas y copias externas pueden desaparecer, quedar expuestas o conservar datos borrados localmente. Un respaldo antiguo autenticado puede estar desactualizado. El truncamiento de Ledger requiere una cabecera esperada de confianza para detectarse. Los fragmentos revelan tamaño y pertenencia a un conjunto, y varias rutas pueden compartir soporte físico. La recuperación puede requerir varias copias de la entrada en memoria. La aplicación no garantiza atomicidad entre destinos externos. Si el proceso termina entre Keychain y la confirmación del archivo, puede requerirse una reparación explícita en aislamiento. El [informe M5](MILESTONE_REPORT.md) recoge los casos pendientes.

## Capacidad y seguimiento M5

Cuando un límite visible se acerca al agotamiento, un corte autorizado por la frase puede recuperar espacio histórico. Con retención completa no se eliminan eventos en silencio para aceptar escrituras. Si el estado operativo por sí solo se aproxima al límite, compactar solo recupera los bytes que ocupa el historial. En este Mac, reconstruir fragmentos sintéticos al máximo usó unos 274 MiB en Rust y 465 MiB en Python. La reparación de elementos Keychain huérfanos y los fallos reales de destinos externos siguen siendo condiciones de aceptación. [Mediciones](M5_ACCEPTANCE.md).

## Límites de la reparación de altas interrumpidas

Una clave de dispositivo anterior sin su candidato autenticado no se puede vincular con seguridad. En ese caso conserva la instalación y usa otra para recuperar. Un proceso interrumpido alrededor del renombrado puede dejar un archivo preparado cifrado. Este archivo no contiene la clave privada de firma ni autoriza cambios por sí solo. Los soportes físicos y la revocación de marcadores de macOS requieren evidencia separada.
