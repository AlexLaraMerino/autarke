# Autarké Knowledge

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Start here {#start}

**Experimental · Use fictional data only. Real credential use is unauthorized.** Knowledge 1.0.0 covers M0–M5 within the limits of [feature status](FEATURE_STATUS.md).

- [Getting started](GETTING_STARTED.md) and [user guide](USER_GUIDE.md)
- [Backups](BACKUP_GUIDE.md) and [portability](DATA_PORTABILITY.md)
- [Recovery R01–R17](RECOVERY_GUIDE.md) and [materials matrix](RECOVERY_MATRIX.md)
- [Incident response I01–I12](INCIDENT_RESPONSE.md), [security](SECURITY_GUIDE.md) and [troubleshooting](TROUBLESHOOTING.md)
- [FAQ](FAQ.md) and [glossary](GLOSSARY.md)
- [Virgil configuration](VIRGIL_PROMPT.md)

## Offline reading {#offline}

Extract the Knowledge Kit and open this index in a local Markdown reader or text editor. Guide links are relative. First compare the ZIP digest with a reference from a trusted channel. After extraction, check the files against `MANIFEST.sha256`. A digest that ships with the same download only detects differences from that value. Keep `VERSION.txt`, the manifest and `LICENSE.txt` with your copies. To preserve tools and code separately, follow the [portability](DATA_PORTABILITY.md) guide. The W2.1 educational sovereignty library is a separate collection and can be read independently.

## Tools included with the kit {#tools}

The ZIP’s `tools/` directory contains M3 HTML, both CLIs, their Python sources, the attributed wordlist and fictional vectors. Run commands documented for the project root from that directory. Before disconnecting, prepare an M3 venv with `reference/python/requirements.txt`; for M5 prepare a separate environment using `reference/python/requirements-m5.txt` at the procedure’s `build/m5-python` path. The kit does not bundle interpreters, Python wheels, compilers or a macOS installer. Standalone HTML needs no runtime dependency beyond a compatible browser.
