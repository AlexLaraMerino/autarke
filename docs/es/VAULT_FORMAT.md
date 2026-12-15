# Formato de bóveda — M4 experimental v1

[English](../../VAULT_FORMAT.md) · [Índice](README.md)

Especificado antes de implementar, 2026-12-10. P-06.1–P-06.8 son direcciones aprobadas, no garantías verificadas. No cambian derivación v1 ni vectores M1–M3. Solo datos ficticios.

## Contenedor binario exacto

Enteros sin signo big-endian. Sin relleno ni bytes finales. Magic: ocho bytes `41 55 54 41 52 4b 45 00` (`AUTARKE` y NUL).

| Posición | Bytes | Valor |
| --- | --- | --- |
| 0 | 8 | Magic |
| 8 | 2 | Versión 1 |
| 10 | 2 | Suite 1: HKDF-SHA256 / AES-256-GCM |
| 12 | 4 | Longitud N de texto/cifrado, 1..16777216 |
| 16 | 32 | Salt nuevo aleatorio del sistema |
| 48 | 12 | Nonce nuevo aleatorio del sistema |
| 60 | N | Cifrado |
| 60+N | 16 | Etiqueta GCM completa |

Longitud exacta N+76. Los 60 bytes de cabecera son AAD, incluidos longitud, nonce y salt. Rechazar magic, versión/suite, límites, truncamientos y bytes sobrantes antes de reservar memoria/descifrar. Autenticar antes de parsear/devolver texto. Un fallo de autenticación nunca significa bóveda vacía.

Por escritura: HKDF-SHA256 Extract+Expand con IKM=Vault Key de 32 bytes, salt de cabecera, info ASCII exacto `autarke/v1/vault-file`, L=32. Cifrar JSON UTF-8 con subclave, nonce y toda la cabecera como AAD. Renovar salt y nonce mediante CSPRNG; abortar si falla. No reutilizar intencionadamente subclave. Persisten riesgos de colisión, RNG e implementación. Archivo local `vault.bin`; `.autarke` se reserva para M5.

## Esquema JSON 1

Campos raíz exactos: `schema` entero 1, `identity_id` UUIDv4 aleatorio minúsculo, `credentials` array máximo 10000. Rechazar campos desconocidos/duplicados. Opcionales ausentes o null; sin otros valores implícitos ni actualizaciones automáticas. UTF-8 y escalares Unicode válidos. Sin índices/metadatos del usuario persistidos fuera.

Credencial: `id` UUIDv4 aleatorio único, `title` <=256 bytes UTF-8, `url` <=2048, `display_username` <=1024, `notes` <=16384, `favorite` booleano, `kind` deterministic/conventional, `created_at`/`modified_at` segundos Unix no negativos con modified>=created, `deleted_at` opcional, `derivation` opcional, `history` array <=1000, `password` opcional.

Determinista: derivation obligatorio, password prohibido e history solo parámetros anteriores. Convencional: contraseña no vacía <=4096 bytes sin controles C0/C1/DEL, sin derivación e historial vacío. Notas pueden tener saltos; contraseñas con controles no están soportadas explícitamente. Título/URL/usuario descriptivo no intervienen en derivación.

Parámetros exactos: `protocol`=autarke/v1, `normalization`=domain-v1, `original_domain` (<=65536 bytes UTF-8), `domain` canónico, `username` exacto, `revision` 1..4294967295, `profile` v1 aprobado. Normalizar original conservando o quitando un www debe coincidir con canónico almacenado; recuperar con el canónico sin quitar de nuevo. Aplicar validación existente. Conservar parámetros anteriores cifrados hasta purgar definitivamente credencial, sin contraseñas históricas. Es retención operativa, no historial soberano.

Rotación/renovación en memoria con contraseña anterior/candidata. Solo confirmar cambio externo activa parámetros y añade los anteriores. Cancelar/bloquear no altera tupla activa. Advertir duplicados, sin fusionar. Papelera usa deleted_at; restaurar lo elimina. Purgar exige confirmación; no elimina garantizadamente snapshots/respaldos.

## Archivos y transacciones

Application Support/Autarke contiene vault.bin, preferences.json no sensible y .vault.lock estable, pieza adicional justificada por exclusión entre procesos. Directorio 0700; archivos protegidos/temporales/lock 0600. Nunca temporales claros, índices ni raíz. Rechazar enlaces simbólicos/archivos no regulares. Conservar última copia cifrada para comparar bajo flock; rechazar cambios de otra instancia en vez de sobrescribirlos.

Guardar: validar estado, cifrar, crear temporal exclusivo aleatorio en mismo directorio, escribir completo, fsync y F_FULLFSYNC, rename atómico, fsync directorio y confirmar. Fallar antes de reemplazar conserva bóveda anterior. Fallar después es commit incierto: bloquear y releer/autenticar, nunca interpretar como vacío o ausencia de cambio. Se inyectarán interrupciones sin afirmar probar todos los fallos físicos. Los temporales sobrantes están cifrados y no se promueven automáticamente.

Dos cuentas Keychain separadas password/vault, vinculadas al servicio/grupo autorizado. Ambas Data Protection=true, synchronizable=false y AccessControl(WhenUnlockedThisDeviceOnly,userPresence), sin alternativa débil. Creación mantiene lock; añadir solo claves ausentes, nunca actualizar desconocidas. Si falla, conservar bóveda existente; limpiar solo claves recién creadas cuando no se comprometió archivo, y mostrar recuperación si no se completa. Bóveda sin claves exige restauración de frase, sin sobrescribir; frase errónea nunca reemplaza. Sin bóveda, crear vacía exige autorización. Claves parciales nunca implican identidad nueva automática.

Eliminar identidad exige confirmación y lectura autenticada nueva de claves. Conservar archivo cifrado si falla borrar alguna clave; si se borran claves pero no archivo, la frase puede restaurarlo. Sin respaldo soberano. Pérdida de Keychain/dispositivo puede perder datos convencionales hasta M5. GCM no detecta reproducir archivos antiguos auténticos sin ancla de vigencia independiente.

## Frontera nativa y ciclo de vida

Elegir ABI C pequeña frente a UniFFI: operaciones fijas, buffers prestados limitados, resultado propio y liberación explícita con limpieza. Sin generadores/dependencias de runtime ni procesos IPC; Swift no duplica derivación. Operaciones: nueva frase, derivar solo Password/Vault Key, contraseña, cifrar/abrir bóveda, generador convencional y dominio canónico. Sin PRK/trazas. Excluir trazas del build de biblioteca ordinaria.

Swift gestiona Keychain/LocalAuthentication, archivos, portapapeles y SwiftUI. Autenticar en lectura efectiva SecItem, no solo interfaz. Claves/estado cargados transitorios. Acciones sensibles con confirmación; eliminar identidad además reautentica. Bloqueo manual/suspensión/pantalla y cinco minutos inactivo descartan estado/claves, invalidan contextos y callbacks; perder foco no bloquea. Limpiar portapapeles a 30 segundos solo si changeCount sigue siendo el de la escritura propia. Preferencias: idioma, apariencia e intervalos acotados, sin secretos.

Borrado de memoria de mejor esfuerzo entre Rust/Swift/COW/bibliotecas/sistema. Data Protection depende de firma, entitlements y perfil válidos; comunicar fallos sin degradar. Distinguir pruebas reales de simuladas. Sin auditoría independiente ni aptitud para producción.

`deleted_at`, cuando existe, debe estar entre `created_at` y `modified_at`, ambos inclusive.
