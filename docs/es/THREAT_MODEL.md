# Modelo de amenazas

**Estado M4 — 2026-12-13:** aceptación experimental superada en el Mac registrado, solo datos ficticios. Véase [evidencia real/simulada](M4_ACCEPTANCE.md). Sin autorizar producción, publicación ni M5.

[English](../../THREAT_MODEL.md) · [Índice](README.md)

Estado: M4 aceptado experimentalmente · Actualizado: 2026-12-13

## Alcance e hipótesis

Alcance actual: especificación aprobada y derivación offline experimental Rust/Python con datos públicos. La coincidencia de salidas es evidencia de interoperabilidad para entradas probadas; no acredita seguridad ante uso adversarial. Se registran amenazas de red, pero requieren otra revisión del protocolo antes de desarrollar red. La aleatoriedad honesta del sistema y bibliotecas confiables son prerrequisitos, no hechos verificados. El usuario necesita un dispositivo confiable al introducir la frase.

## Activos y fronteras de confianza

| Activo | Frontera y exposición |
| --- | --- |
| Frase, entropía original y PRK | Ceremonia raíz transitoria; comprometerlos atraviesa todos los sectores |
| Password Key | Custodia nativa hacia motor de derivación; su filtración expone contraseñas derivables |
| Vault Key y metadatos descifrados | Almacén del sistema hacia aplicación desbloqueada; el disco solo debe contener cifrado autenticado |
| Claves privadas soberanas de autoridad, historial y respaldo | Derivadas temporalmente para operaciones soberanas; no almacenamiento cotidiano |
| Claves de firma y transporte del dispositivo | Identidad de instalación; no intercambiables con autoridad soberana |
| Contraseñas, notas y archivos de recuperación | Pantalla, portapapeles, IPC del navegador, exportaciones y medios extraíbles son vías separadas |
| Certificados, épocas y puntos de control | Frontera de autenticidad y vigencia entre estado local y archivos o pares no confiables |

El compromiso de la raíz domina la separación sectorial. Identificadores de descubrimiento y longitudes de cifrado pueden revelar relaciones sin texto claro. No se afirma que una clave simétrica operativa sea inextraíble por hardware.

## Adversarios y defensas previstas

| Adversario | Defensa prevista | Límite residual |
| --- | --- | --- |
| Ladrón de disco o archivos cifrados | Protección de claves del sistema y cifrado autenticado | Dispositivo desbloqueado, sistema débil o claves copiadas lo derrotan |
| Archivo o par local malicioso | Parseo limitado, autenticación, certificados y validación semántica | Los datos antiguos auténticos pueden estar obsoletos |
| Dispositivo autorizado comprometido o revocado | Épocas nuevas aleatorias y comprobación explícita de autorización | Datos y contraseñas anteriores siguen expuestos; los pares aislados desconocen revocaciones nuevas |
| Web o extensión maliciosa | Custodia nativa y autorización de origen por solicitud | El malware local puede saltarse la intención de la interfaz; IPC pendiente |
| Atacante de distribución | Dependencias revisadas, distribución confiable y verificación de recuperación offline | Ni código abierto ni firmas eliminan el riesgo del autor confiable comprometido |
| Ladrón de frase o coacción | Seguridad física de la frase y migración de identidad | No hay defensa criptográfica una vez divulgada la raíz |

## Objetivos que requieren evidencia

Derivación independiente reproducible, compartimentación, almacenamiento confidencial autenticado, uso cotidiano sin raíz, lectura posterior del historial solo soberana y recuperación independiente. Cada uno necesita pruebas y revisión de implementación. M2 demuestra coincidencia de derivación en el corpus público documentado; M4 implementa/prueba persistencia experimental, custodia real superada en aceptación experimental local y permisos soberanos/recuperación completa siguen pendientes.

## Garantías expresamente ausentes

Sin protección frente a un dispositivo totalmente comprometido durante el uso, conocimiento global del último estado offline, borrado físico garantizado, disponibilidad sin respaldos, ocultación de todo metadato de tráfico o detección de rollback tras perder todo el estado local. El cifrado soberano no impide que un autor conserve el texto que produjo.

## Cuándo revisar

Actualizar este modelo al añadir persistencia, ceremonias raíz, HTML de recuperación, IPC nativo, sincronización, proveedores externos o canales de distribución. Comprobar avisos en ambos idiomas y vincular cada mitigación anunciada a evidencia concreta, no a una tarea futura.

## Frontera adicional M3

El HTML y su navegador pasan a manejar la raíz de confianza, igual que terminal, Python y sus paquetes. Una sustitución hostil puede omitir o cambiar CSP; extensiones o sistema hostiles pueden observar entradas y resultados. CryptoKeys no exportables no impiden invocarlas desde código malicioso autorizado. CSP local, ausencia de almacenamiento/red, resultado oculto y limpieza de mejor esfuerzo solo reducen exposición accidental. La evidencia offline corresponde a procesos probados bajo la política registrada, no a futuros navegadores, copias descargadas ni servicios de fondo. Poseer el dominio oficial no resuelve esta frontera de autenticidad.

## Fronteras probadas M4

Nuevas fronteras: buffers C prestados/con propietario Swift↔Rust y custodia nativa↔texto claro transitorio. Autenticar antes del esquema; rechazar ambigüedad/versiones y acotar memoria. flock/comparación protegen escritores cooperativos, no malware del usuario/proceso ni sustitución hostil de directorios superiores.

Pérdida real de clave no recreó/sobrescribió bóveda; frase correcta reparó conservando cifrado exacto y frase errónea falló. Cancelación real conservó archivo/elementos protegidos. Pantalla/suspensión/manual/inactividad limpiaron interfaz; fallos/callbacks del modelo complementan pruebas reales. Manipulación, clave incorrecta y esquema inválido fallan; rollback auténtico sigue posible. Interrupción inyectada no equivale a corte físico de disco/controlador.

Autenticación comprometida o inyección en aplicación firmada permite leer claves operativas. Datos convencionales requieren archivo; sin respaldo soberano completo antes de M5. Búsqueda acotada de logs y limpieza de memoria no prueban resistencia a copias del sistema. [Alcance](M4_ACCEPTANCE.md).

## Fronteras propuestas M5

Una instalación certificada puede producir respaldos y eventos falsos plausibles. La raíz autoriza nuevas instalaciones y cortes. Vincular localmente el manifiesto firmado completo, derivarlo de nuevo en recuperación y validar cada autor. Un sistema de archivos hostil puede retroceder todas las referencias juntas. Véanse contratos de [respaldo](SOVEREIGN_BACKUP_FORMAT.md), [distribución](DISTRIBUTED_BACKUP_FORMAT.md) y [ledger](LEDGER_FORMAT.md).
