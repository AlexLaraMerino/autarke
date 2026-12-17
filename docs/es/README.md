# Autarké

**Estado actual.** M0–M5 son experimentales. M5 superó la aceptación del 15 de diciembre de 2026 dentro del alcance documentado. M6 está en pausa y M7 no se ha iniciado. Usa solo datos ficticios. Autarké carece de auditoría independiente y el uso con credenciales reales no está autorizado.

Autarké no custodia secretos ni ofrece recuperación centralizada. Perder los materiales necesarios puede hacer imposible la recuperación. Virgil 1.1.0 es una guía documental experimental. Las respuestas del modelo pueden ser incorrectas. Contrasta los procedimientos con Knowledge y las especificaciones. [Política de seguridad](SECURITY.md) · [Riesgos](RISKS.md) · [Aceptación M5](M5_ACCEPTANCE.md)

[English](../../README.md) · [Índice](README.md)

**Tu semilla. Tus contraseñas. Tu libertad.**  
**Gratis. Privado. Independiente.**

Autarké es un gestor de credenciales offline y de autocustodia en fase de diseño. Busca regenerar contraseñas de forma determinista y recuperar datos sin la aplicación original ni un proveedor de servicios.

## Estado real

M1 dispone de especificación de derivación aprobada por el propietario. M2 dispone de implementaciones experimentales independientes Rust y Python, 27 vectores públicos fijos y pruebas offline de interoperabilidad superadas (4875 casos por implementación). M3 incorpora [HTML de recuperación](../../recovery.html) autónomo bilingüe y [terminal sin trazas](../../recovery_cli.py), todavía no publicados. No hay versión de producción ni estable; M4 incorpora código nativo y almacenamiento cifrado experimental con aceptación real de custodia superada en el Mac registrado. No existe auditoría independiente. Utilizar solo datos públicos ficticios. Véanse [Pruebas](TESTING.md) e [Informe](MILESTONE_REPORT.md); la evidencia de pruebas no es una garantía general de seguridad.

## Requisitos de producto confirmados

- Siempre gratuito y completamente abierto como objetivo del proyecto; financiación exclusivamente mediante donaciones voluntarias en Bitcoin. Sin suscripciones, anuncios ni funciones premium.
- Sin servidores del proyecto, telemetría, recopilación de datos ni registro externo del usuario; todas las operaciones esenciales deben funcionar offline.
- Recuperación independiente de Autarké, materiales e interfaces en inglés y español, código e identificadores técnicos exclusivamente en inglés (`autarke`).
- Sin almacenamiento permanente de frase, entropía original, PRK ni claves privadas soberanas; claves operativas protegidas por el sistema operativo.
- macOS primero. El protocolo y la recuperación independiente preceden a la aplicación.

El propietario aprobó MIT para el motor, implementaciones independientes, herramientas de recuperación y vectores propios, GPL-3.0-only para clientes oficiales y CC-BY-SA-4.0 para la documentación. Véanse [Licencias](LICENSING.md) para el detalle y el compromiso fundacional, [Marca](TRADEMARKS.md), [Contribuciones](CONTRIBUTING.md) y [Preparación para publicar](../licensing/PUBLICATION.md). La distribución pública sigue pendiente.

## Lectura recomendada

| Documento | Propósito |
| --- | --- |
| [Manifiesto](MANIFESTO.md) | Misión y límites |
| [Especificación](SPECIFICATION.md) | Protocolo en borrador y bloqueos de publicación |
| [Seguridad](SECURITY.md) | Desarrollo y comunicación de vulnerabilidades |
| [Riesgos](RISKS.md) | Limitaciones en lenguaje sencillo |
| [Modelo de amenazas](THREAT_MODEL.md) | Activos, adversarios y fronteras de confianza |
| [Arquitectura](ARCHITECTURE.md) | Diseño inicial pequeño y ciclo de claves |
| [Red](NETWORK.md) | Diseño futuro de sincronización local |
| [Hoja de ruta](ROADMAP.md) | Hitos ordenados y criterios de aceptación |
| [Decisiones](DECISIONS.md) | Requisitos confirmados, propuestas y cuestiones abiertas |
| [Pruebas](TESTING.md) | Vectores y reproducción offline |
| [Informe de hitos](MILESTONE_REPORT.md) | Cambios, resultados y cuestiones pendientes |
| [Avisos de terceros](THIRD_PARTY_NOTICES.md) | Procedencia del diccionario y licencias |

## Estructura inicial del repositorio

Los documentos ingleses están en la raíz; sus equivalentes españoles en `docs/es/`, con los mismos nombres. `core/` contiene la biblioteca Rust experimental y su adaptador de pruebas con Cargo.lock; `reference/python/` contiene la referencia independiente, requisitos fijados y diccionario inglés incluido; `tests/` contiene verificaciones de solo lectura y `tests/vectors/` resultados intermedios ficticios. Véanse [Pruebas](TESTING.md) para preparación y comandos offline.

No se ha añadido base de datos. El código nativo está en `apps/macos/`. `recovery/` contiene motor JavaScript independiente, interfaz bilingüe, estilos/plantilla y motor de terminal sin trazas; `tools/build_recovery.py` genera determinísticamente `recovery.html`, hashes CSP y checksum acompañante. Véase [compilación macOS](MACOS_BUILD.md) para el objetivo nativo experimental. `.venv/` local y compilados Rust están excluidos. Preparar la compilación descarga dependencias; las pruebas de ejecución no necesitan conexión.

## Advertencia de recuperación

La frase por sí sola no identifica servicios, usuarios, revisiones ni perfiles, y no puede regenerar contraseñas aleatorias ni notas. Conservar por separado los metadatos de recuperación y los respaldos cifrados. No reutilizar una frase de una wallet Bitcoin ni usar frases públicas de prueba en cuentas reales.

## Experimento de recuperación local y dominio oficial

Abrir `recovery.html` directamente en un navegador compatible; el HTML no necesita servidor ni archivos vecinos. Solo se autorizan semillas públicas ficticias. Para terminal con repositorio y entorno Python preparado: `.venv/bin/python recovery_cli.py --lang es` (o `--lang en`). Véanse [Pruebas](TESTING.md) para reproducción y límites de navegadores.

El propietario identifica `autarkeproject.org` como dominio oficial, adquirido el 10 de diciembre de 2026. Es un registro documental; no se ha desplegado web, DNS ni distribución pública.

## Experimento nativo M4 — aceptado localmente

La aplicación firmada SwiftUI/Rust superó aceptación experimental real el 2026-12-13. [Compilar/ejecutar](MACOS_BUILD.md), [formato](VAULT_FORMAT.md), [evidencia real/simulada](M4_ACCEPTANCE.md) e [informe](MILESTONE_REPORT.md) delimitan alcance. Probados contraseña/Touch ID, cancelación, reapertura, restauración/reparación, gestión, bloqueo de pantalla/suspensión/inactividad y eliminación con datos ficticios. Recuperación conserva salidas.

La aplicación firmada siguió siendo experimental tras la aceptación M4. La prueba registrada usó una identidad ficticia vacía. Consulta la sección M5 para el alcance de la siguiente aceptación y la [procedencia de la marca](TRADEMARKS.md) para la identidad visual.

## M5 experimental

La pestaña Soberanía, en una compilación separada, admite respaldos portables, fragmentos 2 de 3, recuperación e historial cifrado. Una herramienta Python de terminal ofrece recuperación independiente. Empieza por la [guía de recuperación](SOVEREIGN_RECOVERY.md) y consulta el [estado de validación](MILESTONE_REPORT.md) antes de probar con datos ficticios.
