# Estado de funcionalidades

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Registro M0–M7 y W3 {#register}

| ID | Hito | Estado | Función y alcance verificado | Evidencia | Guía |
| --- | --- | --- | --- | --- | --- |
| F00 | M0 | Documentado | Documentación de alcance y modelo de amenazas | SPECIFICATION.md / THREAT_MODEL.md | [F00](DATA_PORTABILITY.md#checklist) |
| F01 | M1–M2 | Experimental comprobado | Derivación v1, domain-v1 y referencias Rust/Python; 4.875 casos por implementación | SPECIFICATION.md / TESTING.md | [F01](USER_GUIDE.md#deterministic) |
| F03 | M3 | Experimental comprobado | Recuperación determinista HTML y CLI, Chromium/WebKit y terminal macOS; Firefox con limitación de arranque, Safari limitado | TESTING.md / SPECIFICATION.md | [F03](RECOVERY_GUIDE.md#r17) |
| F04 | M4 | Experimental comprobado | Bóveda, credenciales, rotación, papelera y Keychain; macOS 27.0.1 arm64 firmado, mínimos e Intel no comprobados | M4_ACCEPTANCE.md / MACOS_BUILD.md | [F04](USER_GUIDE.md#maintenance) |
| F05 | M5 | Experimental comprobado | Contenedor, pares 2 de 3, Ledger y restauración en Mac arm64 y Python M5; nueva clave por instalación | M5_ACCEPTANCE.md / SOVEREIGN_RECOVERY.md | [F05](BACKUP_GUIDE.md#contents) |
| F051 | M5 | Experimental comprobado | Horario al desbloquear, permisos POSIX y reconciliación por digest comprobados en Mac firmado; no daemon | M5_ACCEPTANCE.md § Interactive acceptance | [F051](BACKUP_GUIDE.md#schedule) |
| F052 | M5 | Parcialmente comprobado | No se ensayó un USB externo físico ni la revocación del token de bookmark; no confundir alivio de permisos con token revocado | M5_ACCEPTANCE.md § Interactive acceptance | [F052](BACKUP_GUIDE.md#manual) |
| F06 | M6 | Futuro | Red, descubrimiento, sincronización y revocación previstos, en pausa; no disponibles en M0–M5 | ROADMAP.md / NETWORK.md | [F06](SECURITY_GUIDE.md#separation) |
| F07 | M7 | Futuro | Clientes adicionales y CLI/TUI completa previstos; no iniciados | ROADMAP.md | [F07](RECOVERY_GUIDE.md#r16) |
| F08 | — | No disponible | Clientes Linux/Windows/móvil y extensión operativa no disponibles en M0–M5 | ROADMAP.md / MACOS_BUILD.md | [F08](RECOVERY_GUIDE.md#r16) |
| F09 | W3 | Documentado | Virgil es configuración documental, sin API, custodia, chatbot alojado ni recuperación criptográfica | VIRGIL_PROMPT.md / W3 | [F09](VIRGIL_PROMPT.md#setup) |

## Cómo interpretar las pruebas {#evidence}

Experimental comprobado significa que pasó el alcance de aceptación indicado, exclusivamente con datos ficticios. El objetivo mínimo de macOS no equivale a ejecución verificada. Las conclusiones vigentes de M5 están en la aceptación interactiva del 15 de diciembre. Las secciones anteriores de ese documento conservan el registro histórico.
