# Portabilidad y continuidad

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Versión 1.0.0 · 2026-12-15 · W3

## Cuatro tipos de portabilidad {#four}

**Conocimiento:** guarda PDF o Markdown abierto, versión, índices y licencias. **Credenciales:** conserva frase por separado, parámetros exactos por entrada y un contenedor verificado para convencionales. **Formatos:** conserva especificación exacta, ejemplos y herramientas de verificación, incluido límite de tamaños. **Aplicaciones:** conserva las implementaciones fuente y versiones; un binario de otra plataforma no se vuelve compatible por usar el mismo formato.

## Lista de conservación {#checklist}

1. Guarda una copia de fuentes y licencia de la revisión probada. Incluye `SPECIFICATION.md`, `VAULT_FORMAT.md`, `SOVEREIGN_BACKUP_FORMAT.md`, `DISTRIBUTED_BACKUP_FORMAT.md`, `LEDGER_FORMAT.md`, `TESTING.md` y los registros M4/M5.
2. Guarda el HTML M3 junto a su suma, CLI M3, CLI M5, wordlist original, referencias Python/Rust y las versiones de intérprete, herramientas y requisitos. Prepara dependencias y verifica en un entorno compatible antes de desconectar. Un ZIP documental no sustituye un entorno de ejecución preparado.
3. Conserva los vectores ficticios v1 y M5 de `tests/vectors/` para probar otra implementación. Guarda hash y procedencia por canal separado y ensaya la recuperación sin web.
4. Custodia por separado materiales reales en un entorno autorizado fuera de este hito experimental. Para un ensayo ficticio, registra dominio canónico, usuario, revisión y perfil, y comprueba un respaldo separado.
5. Tras migrar, confirma entradas, versión y recuentos antes de retirar una copia. Detente ante formatos no reconocidos; no se garantiza que futuros lectores interpreten toda versión histórica.
