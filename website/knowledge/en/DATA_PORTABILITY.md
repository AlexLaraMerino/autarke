# Portability and continuity

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Four kinds of portability {#four}

**Knowledge:** keep open Markdown or PDF, version, indexes and licenses. **Credentials:** keep the phrase separately, exact parameters for each entry, and verified ciphertext for conventional values. **Formats:** preserve the exact specification, examples and verification tools including size limits. **Applications:** preserve source implementations and versions; binaries do not become platform-compatible simply by sharing a format.

## Preservation checklist {#checklist}

1. Preserve sources and licenses from the tested revision. Include `SPECIFICATION.md`, `VAULT_FORMAT.md`, `SOVEREIGN_BACKUP_FORMAT.md`, `DISTRIBUTED_BACKUP_FORMAT.md`, `LEDGER_FORMAT.md`, `TESTING.md` and M4/M5 records.
2. Keep the M3 HTML and digest, M3 CLI, M5 CLI, original wordlist, Python/Rust references and interpreter, tool and requirements versions. Prepare dependencies and verify a compatible environment before disconnecting. A documentary ZIP cannot replace a prepared execution environment.
3. Keep the fictional v1 and M5 vectors under `tests/vectors/` to test another implementation. Preserve digest and provenance separately and rehearse without the website.
4. Keep any real materials separately in an authorized environment outside this experimental milestone. In a fictional drill record canonical domain, username, revision and profile, and verify a separate backup.
5. Verify entries, version and counts after migration before retiring a copy. Stop on unknown formats; future readers are not guaranteed to interpret every historical version.
