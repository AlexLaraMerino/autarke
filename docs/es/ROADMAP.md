# Hoja de ruta

## Hito vigente · 15 de diciembre de 2026

M5 quedó [aceptado experimentalmente](M5_ACCEPTANCE.md). M6 queda en pausa durante L0 y el trabajo web. El [borrador de protocolo](NETWORK_PROTOCOL.md) y las [decisiones pendientes](DECISIONS.md#decisiones-de-revisión-m61) están listos para revisión del propietario. Cada fase posterior requiere autorización propia.

| Fase | Resultado exigido |
| --- | --- |
| M6.1 | Revisión del propietario de formatos, límites, riesgos y matriz de permisos |
| M6.2 | Vectores independientes de formatos/autoridad y transacciones sin regresión Offline |
| M6.3 | Rutas locales, TLS mutuo, descubrimiento y evidencia de bloqueo/captura verificados |
| M6.4 | Pruebas reales de emparejamiento, conflictos, archivos y QR convencional/con centauro |
| M6.5 | Cierre adversarial de restauración, particiones, revocación y épocas/checkpoints |

[Criterios completos](NETWORK_TEST_PLAN.md). M7 y Autarké Web siguen como trabajo futuro.

## L0 — licencias aprobadas

[Política de licencias](LICENSING.md) y [preparación para publicar](../licensing/PUBLICATION.md). MIT para componentes reutilizables y código web, GPL-3.0-only para clientes oficiales y CC-BY-SA-4.0 para documentación, Knowledge y Virgil. La marca se rige por su [política propia](TRADEMARKS.md). La incorporación de avisos y la revisión del paquete final preceden a una autorización separada para publicar.

## Material histórico

[English](../../ROADMAP.md) · [Índice](README.md)

Estado: M4 aceptado experimentalmente · Actualizado: 2026-12-13

No se comprometen fechas ni supuestos de equipo. Avanzar por evidencia, sin crear todos los componentes propuestos a la vez.

| Hito | Trabajo y criterio de aceptación | Estado actual |
| --- | --- | --- |
| M0 — Fundamentos | Diez documentos en ambos idiomas, estados coherentes, revisión inicial del diseño y decisiones pendientes explícitas | Borrador creado; pendiente revisión del propietario |
| M1 — Protocolo exacto | P-01–P-04 aprobados por propietario; bytes, gramática y errores documentados y revisados localmente | Completo para derivación experimental; sin auditoría independiente |
| M2 — Derivación independiente | Rust/Python coinciden en 27 vectores fijos y 4875 casos cada uno; 8 pruebas Rust y 15 Python, todo con red bloqueada por el sistema | Aceptación local superada; solo experimental |
| M3 — Recuperación independiente | HTML bilingüe autónomo/Web Crypto y terminal sin trazas; 27 vectores, 128 derivaciones cruzadas adicionales y pruebas locales de navegador/CSP y bloqueo IP | Aceptación experimental local superada; limitación Firefox y revisión de publicación pendientes |
| M4 — Bóveda macOS local | SwiftUI/Rust, custodia del sistema verificada, almacenamiento autenticado, uso ordinario sin raíz, confirmaciones sensibles e interfaz bilingüe; pruebas de corrupción, fallos y recuperación | Aceptación experimental superada 2026-12-13; solo datos ficticios |
| M5 — Artefactos soberanos | Formato `.autarke` revisado, recuperación completa con frase y archivo, escritura de historial sin lectura y política de borrado y retención; pruebas entre herramientas | Abierto · [evidencia firmada y casos pendientes](M5_ACCEPTANCE.md) |
| M6 — Red local | Emparejamiento y autorización revisados, épocas aleatorias, revocación, conflictos explícitos y pruebas de particiones y rollback; sin servidores obligatorios | Futuro |
| M7 — Autarké CLI/TUI | Cliente Rust nativo completo sin GUI, objetivo x86-64/ARM64, modo aislado offline, equipo dedicado a identidad e independencia de tiendas | Futuro |

M3 cubre inicialmente recuperación determinista individual; la bóveda completa requiere el formato y almacenamiento de M4–M5. No anunciar uno como si fuera el otro.

## Trabajo inmediato

Aceptación real M4 completada en [el alcance registrado](M4_ACCEPTANCE.md). Mantener compatibilidad de recuperación y cerradas puertas de uso real/publicación. M5 se autorizó el 2026-12-14. El informe M5 recoge evidencia y casos pendientes. La procedencia del centauro, las condiciones de distribución, la revisión independiente y la cobertura amplia de plataformas/accesibilidad siguen pendientes.

## Condiciones de publicación

Cerrar la [revisión de publicación de L0](../licensing/PUBLICATION.md) y resolver las condiciones de distribución, establecer contacto de seguridad, revisar independientemente la implementación, verificar recuperación offline y manejo de claves, y publicar límites bilingües. Esta hoja de ruta no autoriza pruebas con usuarios reales. Un requisito sin cumplir debe seguir visible.

## Aplazado deliberadamente

Ahora no habrá wallet, web, implementación poscuántica, relay de Internet, servidores, integración de almacenamiento externo ni motor genérico de eventos. Añadir cada elemento cuando un hito concreto lo necesite. Los riesgos poscuánticos y migración de versiones permanecen documentados en Riesgos y Decisiones.

## Futura web de soberanía digital

Guías gratuitas EN/ES sobre autocustodia, privacidad por diseño, ordenadores dedicados offline, recuperación independiente, separación de semillas Bitcoin y Autarké, conservación de respaldos y transparencia de riesgos. Bitcoin inspira la filosofía. Autarké Authenticator/TOTP sigue como idea no comprometida.

## Estado del cierre M5

M5 sigue activo mientras se completan las comprobaciones de seguridad pendientes del [registro de cierre](M5_ACCEPTANCE.md). Se mantiene la aceptación provisional de los resultados criptográficos y las cuatro restauraciones firmadas anteriores.
