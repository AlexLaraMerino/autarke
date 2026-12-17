# Registro de decisiones

**Revisión vigente:** M5 aceptado experimentalmente el 15 de diciembre de 2026. Las decisiones M6.1 al final requieren aprobación previa a la implementación.

**Estado M4 — 2026-12-13:** aceptación experimental superada en el Mac registrado, solo datos ficticios. Véase [evidencia real/simulada](M4_ACCEPTANCE.md). Sin autorizar producción, publicación ni M5.

[English](../../DECISIONS.md) · [Índice](README.md)

Estado: M4 aceptado experimentalmente · Actualizado: 2026-12-13

## Interpretar los estados

**Confirmado**: requisito explícito del encargo; no implica validación técnica. **Propuesto**: recomendación de diseño pendiente de revisión. **Pendiente**: elección o contradicción sin resolver. **Futuro**: fuera del hito actual deliberadamente. **Riesgo conocido**: exposición documentada. **Garantía verificada**: exige evidencia; todavía no hay ninguna. Los identificadores son comunes a ambos idiomas. Inglés y español deben evolucionar juntos; ninguna traducción prevalece silenciosamente.

## Requisitos confirmados

| ID | Requisito |
| --- | --- |
| C-01 | Gratuito, completamente abierto como objetivo, solo donaciones voluntarias Bitcoin; sin servidores, telemetría, publicidad, suscripciones ni niveles premium |
| C-02 | Operaciones esenciales offline, recuperación independiente, sin registro externo del usuario; aclarar cuentas de distribución en P-07 |
| C-03 | Entropía del sistema de 256 bits en 24 palabras BIP39; entropía original como entrada raíz; sin raíz ni claves privadas soberanas persistidas |
| C-04 | HKDF-SHA256 completo y sectores independientes versionados; sin primitivas propias; la construcción necesita revisión |
| C-05 | No almacenar contraseñas deterministas, cifrar las aleatorias y conservar parámetros de recuperación |
| C-06 | Bóveda AES-256-GCM local y claves operativas protegidas por el sistema; verificar implementación antes de afirmar seguridad |
| C-07 | Materiales en inglés y español, código inglés, macOS primero, protocolo antes que aplicación |
| C-08 | Frase necesaria para acciones soberanas; nunca reactivar la identidad anterior de una instalación revocada |
| C-09 | Sin resolución silenciosa de conflictos de contraseñas, transferencia de semilla ni Internet obligatorio |
| C-10 | Sin commits, publicación de repositorio ni sobrescritura de trabajo sin autorización |

## Decisiones de derivación aprobadas — 2026-12-10

Estas cuatro decisiones son requisitos aprobados por el propietario, no garantías de seguridad verificadas. Los bytes y gramática exactos están en [Especificación](SPECIFICATION.md).

| ID | Decisión aprobada | Evidencia y alcance pendiente |
| --- | --- | --- |
| P-01 | Entropía BIP39 inglesa original de 32 bytes; HKDF-SHA256 completo, salt ASCII `autarke/v1/root`, siete info exactos y salidas de 32 bytes | Coinciden los intermedios públicos Rust/Python; conversiones asimétricas pendientes de otros hitos |
| P-02 | Serialización con longitudes u32be, contadores desde 0, alfabetos y perfiles fijos, umbrales 216/248/250, rechazo de candidato completo, revisión 1..4294967295 | Pasan trazas públicas y límites sintéticos; la confirmación manual de rotación pertenece a una aplicación futura |
| P-03 | Gramática domain-v1 ASCII exacta, elección www conservadora explícita, conservar puertos explícitos, un punto final, sin conversiones Unicode ni literales IP | Probados casos positivos, negativos e idempotencia; los orígenes de autocompletado siguen separados |
| P-04 | 24 palabras BIP39 inglesas con checksum; separadores y mayúsculas ASCII, sin PBKDF2/passphrase; usuario UTF-8 exacto hasta 1024 bytes sin controles | Probados ciclos BIP39 independientes y límites UTF-8; M4 añade generación experimental aleatoria; custodia real validada en aceptación experimental M4 |

### Aclaraciones resueltas en la revisión M1

El propietario solicitó una gramática exacta. La revisión concreta separadores CR/LF, rechazo de DEL, entrada completa de dominio/URL en ASCII imprimible sin barra inversa, aceptación de ceros iniciales en puertos con salida canónica, exclusión de IPv4 decimal con puntos y rechazo de quitar www si produce tal literal IP. Punycode solo se valida sintácticamente como ASCII, sin afirmar validación IDNA. Los avisos Cf/espacios son orientativos. Las longitudes se calculan desde las cadenas exactas: salt raíz de 15 bytes y contexto de credencial de 21 bytes. El agotamiento solo falla al pedir otro byte tras el bloque final. Se resuelven gramática y límites sin cambiar cadenas ni algoritmos criptográficos aprobados.

## Decisiones posteriores a derivación

| ID | Pregunta o propuesta | Cómo cerrarla |
| --- | --- | --- |
| P-05 | Suites HPKE de historial y respaldo, vinculación de claves y contenedores; evitar descifrado soberano con Vault Key ordinaria | Matriz revisada de permisos y claves y formato recuperable entre herramientas |
| P-06 | P-06.1–8 aprobadas/implementadas; M4 aceptado experimentalmente 2026-12-13 | Aceptación real local superada; no garantía general |
| P-07 | Modelo de L0 aprobado. Quedan pendientes titularidad y avisos, procedencia de marca, revisión de dependencias por destino y condiciones del canal. | [Política](LICENSING.md) · [Revisión de publicación](../licensing/PUBLICATION.md) |
| P-08 | Event Sourcing/DAG, certificados, emparejamiento, corte de revocaciones y recuperación de épocas aleatorias | Protocolo de red revisado aparte y pruebas de particiones y conflictos, tras los hitos locales |
| P-09 | Borrado frente a historial inmutable y respaldos anteriores | Retención, ciclo de claves, compactación y límites de borrado explícitos |
| P-10 | Compatibilidad permanente frente a algoritmos antiguos inseguros | Política con recuperación explícita, avisos y sin degradación silenciosa |
| P-11 | Comunicación de vulnerabilidades y revisión independiente | Contacto confidencial atendido y alcance de revisión documentado antes de publicar |

## Hallazgos iniciales de arquitectura

1. **La recuperación es condicional.** La semilla no contiene metadatos de cuentas, contraseñas aleatorias, notas ni épocas aleatorias. Hace falta conservar parámetros exactos o un archivo íntegro y el material envuelto necesario de épocas. Almacenar y probar esos artefactos.
2. **La revocación tiene límites.** Quien tenga Password Key sigue derivando contraseñas conocidas; rotar épocas no rota Password Key ni credenciales externas. La frase comprometida permite reautorizar soberanamente. Cambiar contraseñas manualmente y, si se compromete la raíz, migrar identidad.
3. **El historial sin lectura restringe lecturas posteriores.** Cifrar a un destinatario público soberano y autenticar autores por separado. Los dispositivos pueden conservar lo que escriben; el encadenamiento no acredita completitud.
4. **Eliminar contradice un archivo inmutable.** Retención y destrucción de claves pueden mejorar el borrado, pero no eliminan exportaciones antiguas, claves copiadas ni snapshots. No prometer historial permanente completo y borrado incondicional a la vez.
5. **Las particiones offline limitan la vigencia.** Un DAG, certificados y firmas no entregan revocaciones desconocidas ni prueban el último estado global. Mostrar incertidumbre y exigir reconciliación explícita.
6. **La normalización forma parte de la criptografía.** Los parsers del sistema pueden romper recuperación. Conservar parámetros canónicos y versiones; separar orígenes de autocompletado y alias de derivación.
7. **Disponibilidad de código no equivale a auditoría.** Coincidir entre implementaciones y usar primitivas consolidadas no demuestra seguridad del protocolo compuesto.

## L0 — licencias y política de código abierto · 2026-12-15

El propietario aprobó MIT para el motor Rust, implementaciones independientes, recuperación, sincronización, vectores propios y código web. Las apps oficiales, la CLI/TUI completa y las extensiones oficiales serán GPL-3.0-only. La documentación, las especificaciones, Knowledge y Virgil serán CC-BY-SA-4.0. La identidad visual sigue su [política independiente](TRADEMARKS.md). El [compromiso fundacional](LICENSING.md#compromiso-fundacional) garantiza la gratuidad oficial con financiación exclusiva mediante donaciones voluntarias en Bitcoin y respeta los derechos comerciales concedidos por las licencias. La revisión de publicación permanece abierta en P-07.

## Revisión preliminar de licencias y Apple — 2026-12-10

*Registro histórico anterior a L0.*

MIT para componentes reutilizables y GPL v3 para aplicaciones siguen siendo propuestas, no licencias adoptadas. Revisar versiones, grafo de dependencias, enlaces estáticos y dinámicos, obligaciones de fuentes, titularidad y capacidad de otorgar permisos adicionales. No se declara compatibilidad general.

Apple publica acuerdos diferentes de desarrollo y distribución que deben revisarse por canal: [acuerdos Apple](https://developer.apple.com/support/terms/). Su [descripción de cuentas de desarrollador](https://developer.apple.com/help/account/basics/about-your-developer-account) muestra que estas cuentas forman parte del flujo de la plataforma. Distribución directa macOS, tiendas e iOS necesitan evaluaciones separadas. No afirmar restricciones idénticas ni compatibilidad GPL incondicional para los tres.

El [texto de GPL v3](https://www.gnu.org/licenses/gpl-3.0.html) debe contrastarse con las condiciones reales del canal, incluidas restricciones a destinatarios y requisitos de instalación cuando correspondan. Falló la consulta automatizada de esta página GNU durante la revisión inicial; la comparación jurídica está incompleta. No se registra una conclusión legal definitiva.

Para firma local M4, propietario autorizó expresamente su cuenta Apple Developer, Mac registrado y perfil/certificado aportados. No se requiere cuenta externa del usuario final para funcionamiento/recuperación independiente. Licencia/canales públicos siguen en P-07; autorización local no los resuelve ni elimina dependencia del proveedor del sistema.

## Futuro y evidencia

Wallet fuera del MVP. Migración poscuántica, otras plataformas, proveedores opcionales y transportes avanzados siguen siendo futuros. La derivación M1 está especificada y los experimentos Rust/Python M2 superaron 27 vectores fijos, 4875 casos cruzados por implementación y pruebas unitarias con red bloqueada por el sistema. Véanse [Pruebas](TESTING.md) e [Informe](MILESTONE_REPORT.md). Es evidencia local reproducible, no auditoría independiente ni ensayo de recuperación de producción. P-05 y P-07–P-11 siguen abiertos; la puerta local M4 de P-06 está cerrada.

## Autorización y decisiones M3 — 2026-12-10

El propietario aceptó provisionalmente M1/M2 experimental y autorizó solo recuperación individual. Implementado: JavaScript independiente con Web Crypto, HTML oscuro bilingüe autónomo, diccionario BIP39 inglés incluido y CSP por hashes; terminal Python interactiva sin trazas separada. No se aprueban garantías de producción ni publicación. Sin bóveda, red, historial, GUI nativa ni generación de secretos.

La recuperación ordinaria solo deriva Password Key. Las claves del navegador son objetos Web Crypto no exportables; no protegen frente a una página maliciosa que las utilice o un equipo comprometido. No se distribuye interfaz de diagnóstico en el HTML. Las pruebas sintéticas instrumentan el código fuente fuera del archivo distribuido. La terminal reutiliza parseo Python y tiene flujo sin trazas propio; no se afirma que sea una cuarta implementación independiente.

Los hashes CSP permiten solo script/estilo incluidos y prohíben red, recursos remotos, workers, formularios y URL base. Meta CSP no impone `frame-ancestors`; no se incluye dando una garantía falsa. La interfaz también rechaza recuperar dentro de marcos o fuera de origen file. Son defensas locales, no comprobaciones de autenticidad. SHA-256 acompañante y compilación determinista ayudan a comparar copias conocidas; queda pendiente distribución/firma confiable en P-07/P-11.

Pasó validación local Chromium y WebKit, con tráfico IP bloqueado por el sistema y solo IPC Unix permitido para coordinar navegadores. Safari nativo pasó una prueba manual local limitada; no se habilitó automatización completa. Playwright Firefox 146.0.1 descargado no arrancó: fallo de permiso de extensión sandbox y framebuffer SWGL. La compatibilidad Firefox no está verificada; no es un fallo declarado de interoperabilidad criptográfica. Resolver antes de anunciar soporte.

## Dominio oficial del proyecto

**Confirmado por el propietario:** `autarkeproject.org` es el dominio oficial, adquirido el **10 de diciembre de 2026**. Se registra el dato proporcionado; no se han realizado acciones de registrador, DNS, hosting, correo, certificados, web ni publicación. Poseer el dominio no autentica un archivo de recuperación ni constituye auditoría. No se deduce una dirección de seguridad.

## P-06.1–P-06.8 — aceptación experimental, 2026-12-13

Aceptación local M4 completada en el Mac registrado. Se cierra la puerta de implementación M4 de P-06, no se concede garantía general de seguridad ni decisión de distribución. [Aceptación](M4_ACCEPTANCE.md) separa sistema real, pruebas asistidas por propietario y simulaciones.

| Decisión | Elección y justificación |
| --- | --- |
| P-06.1–2 | DP Keychain no sincronizable, WhenUnlockedThisDeviceOnly/userPresence y solo dos claves operativas. Probados contraseña/Touch ID, denegación sin interacción, cancelación y acceso nuevo para eliminar identidad. |
| P-06.3–4 | Archivo autenticado estricto, HKDF completo/salt+nonce nuevos, 0700/0600, flock/comparación del cifrado, fsync/F_FULLFSYNC y rename atómico. Archivo de bloqueo justificado por escritores incompatibles; commit incierto falla cerrado. |
| P-06.5 | Cancelación/generación y limpieza rechazan resultados tardíos; temporizadores acotados y changeCount no borran portapapeles sustituido. Probados bloqueo manual/inactividad/pantalla/suspensión reales; sin prometer borrado físico. |
| P-06.6 | Dos tipos concretos, renovación preparada/confirmada, parámetros previos cifrados y papelera/purga confirmada. Sin base de datos ni framework de eventos. |
| P-06.7 | ABI C de siete operaciones frente a UniFFI evita generador/dependencia de ejecución para interfaz pequeña. Entradas acotadas prestadas, salida con propietario/liberación/limpieza, estados fijos y contención de unwind; propiedad manual necesita revisión. Swift gestiona sistema, Rust criptografía; sin IPC/procesos ni criptografía Swift duplicada. Trazas excluidas de producción. |
| P-06.8 | CSPRNG del sistema y rechazo, máscara independiente, 8..128/inicial 24. Sin modificar protocolo determinista. |

Se corrigieron dos defectos reales: perfil en Contents, no Resources; CFEqual entre ACL opacas persistidas/construidas no verifica equivalencia semántica. No se debilitaron flags de creación. Se usan metadatos públicos y lectura SecItem protegida, complementados con pruebas positivas/negativas reales. Añadidas etiquetas accesibles bilingües.

Propietario autorizó expresamente su cuenta de desarrollador para esta compilación local firmada. Siguen abiertos P-07 licencias/canales públicos, P-05 respaldo soberano, revisión independiente y recurso original del centauro. La aceptación no autoriza M5 ni publicar.

## Decisiones de implementación M5 · 2026-12-14

- P-05.1–3, P-05.7. Reutilizar sectores HKDF separados. Usar bibliotecas para HPKE Base de RFC 9180, Ed25519 de RFC 8032 y claves de dispositivo aleatorias, certificadas e independientes. Vincular tipo y suite a la cabecera y autenticar los bytes exactos del JSON.
- P-05.4–6, P-09. Confirmar bóveda y Ledger cifrados juntos, registrar la intención de publicación externa y exigir la frase para cortar prefijos históricos. El historial de credenciales parte desactivado. La política limitada requiere un corte explícito autorizado con la frase.
- P-05.8–9. Implementar Rust y Python de forma independiente. Conservar el HTML existente para recuperación individual. La recuperación soberana en navegador queda pendiente de revisar una biblioteca offline y su empaquetado. Dividir el cifrado con interpolación GF(256) fija 2 de 3 y coeficientes uniformes.
- Para restauraciones ficticias firmadas, usar una variante aprovisionada y aislada con rutas locales y servicio de Keychain propios. La aceptación sigue pendiente.

## Decisiones de aceptación M5

Se conservan los límites locales y portables. Mostrar el tamaño exacto del estado confirmado, los bytes decodificados de eventos y su recuento, con aviso al 80 % de cualquiera de los tres. Rechazar la escritura excesiva antes de publicarla y requerir que se posponga o se autorice la compactación. Las instalaciones QA firmadas por nombre aíslan registros y claves de dispositivo. El fallo documental de gf256 sigue visible con las características de compilación habituales. [Evidencia de aceptación](M5_ACCEPTANCE.md).

## Alta interrumpida y conciliación M5

Usar una bóveda candidata v2 cifrada bajo el bloqueo local existente antes de cambiar la custodia. Reanudar solo tras elección explícita, comprobación de la frase y verificación protegida de las claves atribuibles. La reparación no elimina elementos protegidos. Comparar por digest los archivos externos en una vista previa de solo lectura y verificarlos de nuevo antes de confirmar la publicación de forma atómica. [Evidencia de cierre](M5_ACCEPTANCE.md).

## Decisiones de revisión M6.1

**15 de diciembre de 2026.** M5 aceptado experimentalmente. El propietario autorizó diseñar P-08.1–P-08.14. Las reglas siguientes son propuestas pendientes de aprobación expresa. Los estados anteriores del registro son históricos.

| Requisito | Propuesta |
| --- | --- |
| P-08.1, P-08.7, P-08.9 | Manifiesto M5 fijado, claves independientes, instalaciones certificadas inmutables, corte firmado, unión de retiradas conocidas y claves nuevas para reincorporar |
| P-08.2, P-08.3 | QR único 120 s, TLS mutuo fijado a la lista, prueba HPKE, TCP local, P2P Apple medido y archivo manual |
| P-08.4, P-08.14 | HMAC rotatorio por enlace, direcciones literales, sin salida alternativa a Internet o relay, desactivar adaptadores que filtren o no puedan aplicarlo |
| P-08.5, P-08.6, P-09 | DAG por registro acotado, conflictos agrupados, resolución explícita y cortes autorizados sin contraseñas anteriores en snapshots nuevos |
| P-08.8 | Épocas aleatorias independientes, envolturas HPKE individuales y compañero soberano opcional separado |
| P-08.10–12 | Modos automático, manual y aislado, compilación Offline con aislamiento del sistema, AirDrop como traslado opcional |
| P-08.13 | Tres variantes estéticas del centauro oficial, alternativa convencional, arte en Web y validación M6.4 |

Aprobación del propietario antes de implementar:

1. Adoptar la gramática CBOR/objetos versionada, envoltorio X.509 Ed25519 y TLS con pines de lista soberana. Probar proveedor/Keychain tras aprobación. Mantener la frase fuera de las comunicaciones.
2. Adoptar cortes y reintegración explícitos, unión de bifurcaciones sin perder revocaciones, grupos de conflictos y checkpoint acotado con pausa de escrituras compartidas al alcanzar límites. Aprobar la extensión cifrada local compatible con recuperación M5 antes de implementarla.
3. Aprobar `.autarkesync` separado y compañero `.autarkeepoch` opcional. Los artefactos M5 siguen legibles con los mismos formatos. Decidir si activar exportación soberana de épocas y su conservación inicial.
4. Aprobar futuros permisos Network y consentimiento de bootstrap/emparejamiento. Exigir rutas locales demostradas y permitir desactivar Bonjour/P2P si falla privacidad o encaminamiento. Autorizar M6.2 y fases siguientes por separado.

[Protocolo](NETWORK_PROTOCOL.md) · [Plan de aceptación](NETWORK_TEST_PLAN.md).

## W4.1 · Alineación de especificaciones aprobada por el propietario

- **W4-D01, resuelto.** La especificación original daba a entender que un objeto Ledger siempre incluía `anchor`. Rust y Python leen respaldos ficticios autenticados con omisión y con null explícito. El tipo real `SovereignLedger` de Swift decodifica ambos como nil y emite `{"frames":[]}` para un Ledger vacío sin ancla. Para conservar los respaldos legítimos, el propietario exige `frames` y hace opcional `anchor`. Los lectores compatibles aceptan ambas representaciones de ausencia. Los escritores pueden usar cualquiera. El campo superior `ledger` sigue siendo obligatorio y puede valer null. Las comprobaciones vigentes de estructura, firma y continuidad se aplican al ancla presente y a la cadena. Las pruebas cruzadas cubren cadenas válidas y rechazos autenticados, incluida la pérdida del ancla que necesita un sufijo conservado. La prueba Swift cubre solo Codable. La comprobación de completitud ante truncamientos sigue necesitando una cabeza externa de confianza.
- **W4-D02, resuelto.** El párrafo histórico español describía una ruta y un digest. La especificación inglesa, el formato local v2 y el tipo Swift `ExportIntent` describen nombres de archivo generados y digests SHA-256 de las salidas cifradas. El propietario aprobó corregir el párrafo español para ajustarlo a los campos persistidos y al comportamiento de recuperación vigente. Las rutas absolutas se excluyen de la intención. Se cotejaron ambos idiomas y los campos `names` y `digests` de `ExportIntent`. La selección de destinos sigue formando parte de la resolución de una exportación interrumpida.
