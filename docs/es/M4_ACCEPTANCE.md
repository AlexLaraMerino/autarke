# Registro de aceptación M4 — completado experimentalmente

[English](../../M4_ACCEPTANCE.md) · [Informe](MILESTONE_REPORT.md) · [Compilación](MACOS_BUILD.md)

**Aceptación experimental superada: 2026-12-13.** Validación real realizada el 2026-12-11 y 2026-12-13 en el Mac registrado con macOS 27.0.1 arm64. Solo datos ficticios. Evidencia local, no auditoría independiente, producción ni autorización de distribuir. Sin iniciar M5.

## Firma y custodia

Perfil `~/Downloads/Autarke_macOS_Development.provisionprofile`, OSX, equipo PC7SYLKHXJ, App ID org.autarkeproject.autarke, válido 2026-12-11–2027-12-11. Dispositivo coincide con **UDID de aprovisionamiento**, distinto del UUID de hardware. SHA-256 del perfil: `4f170892de2dba9cbded0d72b01644385eadc9540e9c8bd3d2806e724abb3317`.

`security find-identity -v -p codesigning` encontró Apple Development: Alex Lara (QD8YKA3N3Y), SHA-1 `DEF22DC597F207B240587B4646441F786245A859`, incluido en perfil y con equipo OU coincidente. Certificado vence 2027-09-14, antes que perfil. Verificación estricta codesign con ancla Apple/App ID/equipo/certificado explícitos repetida el 2026-12-13. Derechos efectivos: App Sandbox, identificadores correspondientes y único grupo Keychain `PC7SYLKHXJ.org.autarkeproject.autarke`. Sin permisos de red/depuración.

Producción conserva Data Protection=true, synchronizable=false y AccessControl(WhenUnlockedThisDeviceOnly,userPresence). Metadatos públicos reales mostraron `aku`, synchronizable 0 y grupo autorizado; lectura de producción exige esos atributos y ACL persistida. Contextos nuevos sin interacción devolvieron -25308 en ambas cuentas; contraseña/Touch ID autorizaron acceso. Sin exportar clave privada de firma, pedir credenciales Apple ni introducir almacén débil.

## Pruebas reales de aplicación/sistema

| Comprobación | Resultado/evidencia |
| --- | --- |
| Crear | Identidad aleatoria BIP39 de 24 palabras de solo lectura, confirmaciones, elementos operativos y archivo reales; recuperación independiente coincide con frase ficticia |
| Restaurar existente | Frase válida incorrecta rechazada con cifrado idéntico; original autenticó y recuperó registros sin reescribir archivo |
| Custodia parcial | Comprobador firmado/autenticado retiró solo Vault Key ficticia coincidente con raíz; aplicación rechazó -25300; frase reparó conservando cifrado exacto/registros |
| Restaurar sin archivo | Tras borrar, restauración exigió autorización explícita de bóveda vacía; no recuperó datos convencionales antiguos |
| Autenticación | Lectura firmada real superada; propietario confirmó por separado contraseña del Mac y Touch ID |
| Cancelación/denegación | Cancelar desbloqueo devuelve -128; denegación sin interacción -25308; cancelar aparte reautenticación de eliminar devuelve -128 y conserva identidad, cifrado exacto y ambas claves protegidas |
| Reapertura/persistencia | Cerrar/abrir/autenticar recuperó credenciales y contraseña convencional esperada; no se probó reiniciar macOS |
| Interoperabilidad | Contraseña visible nativa coincide con Rust/Python/JavaScript; 27 vectores originales intactos |
| Generador convencional | Interfaz generó candidata de 24 caracteres con todos los grupos; cancelar conservó contraseña pública almacenada |
| Edición/renovación | Pruebas descriptivas/modelo conservan derivación; cancelar candidata real conserva revisión 1; confirmación ficticia activa revisión 2/parámetros previos cifrados. Sin modificar servicio externo |
| Favoritos/borrado | Favorito, papelera/restauración y purga reales; Python verificó ausencia convencional y conservación de revisión/historial |
| Eliminar identidad | Propietario confirmó borrado irreversible y autenticó; ambas cuentas devolvieron -25300 y archivo actual ausente |
| Bloqueo manual/inactividad | Atajo limpió resultados; temporizador real reducido a 30 segundos bloqueó; restaurados 300 segundos |
| Pantalla/suspensión | Propietario realizó ambas transiciones; aplicación observada bloqueada sin contraseña antes visible a unos 40 segundos, antes de inactividad en 300; desbloqueo firmado posterior superado |
| Teclado/accesibilidad | Tab y etiquetas EN/ES comprobadas; propietario confirmó etiquetas/navegación comprensibles en revisión limitada VoiceOver en español |
| Archivos | Directorio real 0700, bóveda/preferencias/lock 0600; cuatro campos no sensibles de preferencias; secuencias conocidas de frase/contraseñas ficticias ausentes del cifrado |
| Logs | Búsqueda acotada de dos horas Autarke/KeychainProbe durante validación sin secuencias ficticias conocidas; no prueba ausencia en todo artefacto |
| Offline | Comprobador con mismos permisos recibió EPERM/EACCES IPv4/IPv6 y después recuperó claves protegidas/reabrió archivo real en mismo proceso. Oráculo Python/interoperabilidad/regresión ejecutados con IP denegada por sistema |

Método: agente ejecutó APIs/comprobaciones de archivos; propietario realizó o confirmó autenticaciones físicas, pantalla/suspensión y VoiceOver. No se deduce acceso positivo de mocks. Una cancelación previa del aviso local no contó como cancelación de reautenticación: esta se repitió y verificó por separado en la bóveda vacía.

## Evidencia automática y simulada

Superadas 14 Rust (8 históricas +6 de ejecución), 4875 casos exactos Rust/Python cada uno, 27 fijos +128 derivaciones entre tres lenguajes, 102 inválidos JS/1024 muestreos, ocho pruebas de recuperación, suites Chromium/WebKit reales de archivo/CSP/portapapeles, 41 comprobaciones nativas, siete pruebas independientes de bóveda y quince de referencia. Suites nativas/offline pertinentes repetidas tras corrección Keychain. Sin regenerar expectativas.

Pruebas nativas incluyen archivos/permisos, exclusión real entre procesos, FFI y portapapeles; también modelo con claves aportadas y fallos de adición/limpieza Keychain **simulados**, escrituras/RNG inyectados y temporizador reducido del modelo. No prueban autenticación del sistema. -34018 del ejecutable sin permisos sigue siendo control negativo esperado, distinto de éxito firmado.

Logs locales en `build/acceptance/` excluido: signing-check.json, partial-key-removal.log, missing-key-repair.log, wrong-seed-preservation.log, permanent-purge.log, identity-deletion.log, canceled-identity-deletion.log, final-state.log y regresiones. Conservada captura QA ficticia cifrada previa a limpieza; purgar actuales no borra copias antiguas. Script/oráculo y frase ficticia públicos son artefactos de desarrollo, no interfaz de recuperación de producción.

## Correcciones y límites

- Perfil localizado en Contents/embedded.provisionprofile, no Resources. Compilar valida fechas/plataforma/dispositivo, certificado/identidad/equipo/App ID y grupo antes de firmar.
- SecAccessControl persistido no era CFEqual al construido aunque descripción coincidía. Esa comparación no válida causaba -25293. Sustituida por atributos públicos/tipo y lectura con ACL persistida. Flags de creación intactos; descripciones nunca se interpretan para autorizar.
- Añadidas etiquetas accesibles bilingües. Aviso genérico antiguo tras interrupción larga no ejecutó contra sesión bloqueada; se descartó/reinició. Confirmación antigua no contó como autorización nueva.
- Python no pudo leer directamente contenedor. Comprobador separado/firmado/sandbox lee ruta propia y solo entrega bytes cifrados, nunca claves/estado claro. Sandbox externo anidado produjo trap libsecinit antes de main; se conservó App Sandbox propio para probar denegación IP. No se desactivó conectividad de servicios/sistema ajenos.
- Sin garantizar borrado físico, canales laterales, claves simétricas inextraíbles ni Secure Enclave directo. Copias Swift/COW/sistema/portapapeles/swap/fallos/capturas siguen siendo riesgo. Corte físico, otros sistemas/arquitecturas, accesibilidad completa y auditoría quedan fuera. Persisten límites históricos Firefox/Safari nativo.
- GCM no detecta rollback auténtico; claves/archivo no son transacción única. Frase sola no recrea contraseñas convencionales/notas/metadatos desconocidos; sin respaldo/historial soberanos antes de M5. Pendientes licencia/distribución pública y centauro original.

## Estado final

Identidad/credenciales ficticias originales purgadas/eliminadas. Para cancelar borrado aparte se conserva **identidad pública ficticia vacía**, bloqueada, con dos elementos operativos protegidos. Python autenticó archivo actual y confirmó cero credenciales; cancelación conservó cifrado exacto. Preferencias: español, apariencia del sistema, 300 segundos inactividad, 30 portapapeles. Nunca usar esta identidad pública conocida para credenciales reales. Sin commits, publicación, notarización, distribución ni implementación M5.
