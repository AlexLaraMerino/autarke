<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
# Inventario de componentes / Component inventory

L0 · 2026-12-15 · [Licencias ES](../es/LICENSING.md) · [Licensing EN](../../LICENSING.md) · [Publicación / Release](PUBLICATION.md)

Inventario base de 194 rutas, ampliado en L0.1, de fuente, documentos, recursos y artefactos de nivel raíz del proyecto. Los árboles de compilación, cachés, entornos, salidas web y la copia W2 se excluyen por directorio. La columna de publicación indica un estado de revisión. / Inventory of 194 source, document, resource and top-level artifact paths. Build, cache, environment, generated website and duplicate W2 trees are excluded by directory. Publication statuses describe review eligibility.

`candidato` = candidate, subject to release checks · `con aviso original` = preserve upstream notice · `revisar` = hold for clearance or dependency notice · `sanear rutas` = remove personal paths · `rutas saneadas` = personal paths removed · `distribución separada` = handle as release artifact · `excluir` = exclude from source release.

## Límites / Boundaries

- **Motor y FFI / Engine and FFI.** El FFI implementado en Rust pertenece al motor MIT. El encabezado del puente existente vive dentro del cliente macOS GPL-3.0-only y se trata como parte de éste. Para publicar un encabezado reutilizable independiente, confirmar su procedencia y tratamiento previamente. El binario actual bajo `core/src/main.rs` es un driver experimental del motor. / Rust FFI and the experimental driver belong to the MIT engine. The client-side bridge header stays in the GPL application boundary.
- **Recuperación / Recovery.** `recovery.html` es una salida de `tools/build_recovery.py` que integra código MIT propio y BIP39 MIT upstream. Conservar su código y su SHA-256 sin cambios en L0. / The standalone HTML retains the upstream wordlist notice and its checksum.
- **Vectores / Vectors.** Los JSON propios, incluidos los nuevos casos HPKE, tienen MIT. El JSON HPKE externo se conserva localmente y quedan por revisar otros anclajes en las pruebas. La licencia declarada cubre las aportaciones propias en archivos mixtos. / MIT covers original work. Track third-party vectors and embedded known-answer excerpts separately.
- **Web.** `website/src/content.mjs` combina código MIT y contenido editorial CC BY-SA. `website/knowledge/**` incluye el prompt Virgil. Mantener CC BY-SA en todas las exportaciones del contenido y marcar el código y los recursos de identidad por separado. / Preserve separate license information in mixed sources and exports. The brand guide prose is documentation, its logos and the depicted assets follow their own rights.
- **Material de revisión / Review artifacts.** Capturas, perfiles, logs, salidas de prueba, HTML y ZIP generados de la web quedan en revisión o excluidos. Evitar cualquier atribución de propiedad basada sólo en estar dentro del repositorio. / The inclusion list never implies ownership of third-party material.
- **Anotaciones / Annotations.** Los identificadores SPDX de componentes de licencia única se declaran centralmente en [REUSE.toml](../../REUSE.toml), sin tocar fuentes. No se afirma cumplimiento REUSE integral. Atribución y avisos para archivos mixtos se verifican según el inventario y los avisos. / Central path annotations cover single-license material. Track mixed and upstream notices separately.

## Árboles excluidos / Excluded trees

| Ruta / Path | Motivo / Reason |
| --- | --- |
| `build/`, `core/target/`, `target/` | Compilaciones, perfiles, aceptación, artefactos y QA / Build, profiles, acceptance and QA outputs |
| `.venv/`, `**/node_modules/`, `**/__pycache__/` | Entornos y cachés / Environments and caches |
| `website/dist/`, `website/website-W2/` y `website/website-W2.zip` | Salidas generadas y duplicados / Generated output and duplicates |
| `**/.DS_Store`, historial y configuración Git local si aparecen | Metadatos de máquina y revisión previa / Machine metadata and pre-release review |

## Rutas existentes / Existing paths

| Ruta / Path | Condiciones / Terms | Publicación / Release |
| --- | --- | --- |
| `.gitignore` | MIT | candidato |
| `ARCHITECTURE.md` | CC-BY-SA-4.0 | candidato |
| `DECISIONS.md` | CC-BY-SA-4.0 | candidato |
| `DEVICE_AUTHORITY.md` | CC-BY-SA-4.0 | candidato |
| `DISCOVERY_PROTOCOL.md` | CC-BY-SA-4.0 | candidato |
| `DISTRIBUTED_BACKUP_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `EPOCH_PROTOCOL.md` | CC-BY-SA-4.0 | candidato |
| `LEDGER_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `M4_ACCEPTANCE.md` | CC-BY-SA-4.0 | candidato |
| `M5_ACCEPTANCE.md` | CC-BY-SA-4.0 | candidato |
| `MACOS_BUILD.md` | CC-BY-SA-4.0 | rutas saneadas |
| `MANIFESTO.md` | CC-BY-SA-4.0 | candidato |
| `MILESTONE_REPORT.md` | CC-BY-SA-4.0 | rutas saneadas |
| `NETWORK.md` | CC-BY-SA-4.0 | candidato |
| `NETWORK_PROTOCOL.md` | CC-BY-SA-4.0 | candidato |
| `NETWORK_TEST_PLAN.md` | CC-BY-SA-4.0 | candidato |
| `NETWORK_THREAT_MODEL.md` | CC-BY-SA-4.0 | candidato |
| `PAIRING_PROTOCOL.md` | CC-BY-SA-4.0 | candidato |
| `README.md` | CC-BY-SA-4.0 | candidato |
| `RISKS.md` | CC-BY-SA-4.0 | candidato |
| `ROADMAP.md` | CC-BY-SA-4.0 | candidato |
| `SECURITY.md` | CC-BY-SA-4.0 | candidato |
| `SOVEREIGN_BACKUP_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `SOVEREIGN_RECOVERY.md` | CC-BY-SA-4.0 | candidato |
| `SPECIFICATION.md` | CC-BY-SA-4.0 | candidato |
| `SYNC_CONFLICTS.md` | CC-BY-SA-4.0 | candidato |
| `SYNC_EVENT_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `SYNC_PACKAGE_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `TESTING.md` | CC-BY-SA-4.0 | candidato |
| `THIRD_PARTY_NOTICES.md` | CC-BY-SA-4.0 propio; avisos upstream conservados | con aviso original |
| `THREAT_MODEL.md` | CC-BY-SA-4.0 | candidato |
| `VAULT_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `apps/macos/Bridge/autarke.h` | GPL-3.0-only; puente del cliente oficial | candidato |
| `apps/macos/Sources/AppModel.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/AutarkeApp.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/CryptoBridge.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/IdentityTransactions.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/KeychainStore.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/Models.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/Sovereignty.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/SovereigntyEnrollment.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/SovereigntyView.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/VaultStore.swift` | GPL-3.0-only | candidato |
| `apps/macos/Sources/Views.swift` | GPL-3.0-only | candidato |
| `apps/macos/Tests/KeychainAcceptance.swift` | GPL-3.0-only | candidato |
| `apps/macos/Tests/NativeTests.swift` | GPL-3.0-only | candidato |
| `apps/macos/Tests/SovereigntyAcceptance.swift` | GPL-3.0-only | candidato |
| `apps/macos/Tests/SovereigntyClosureProbe.swift` | GPL-3.0-only | candidato |
| `apps/macos/Tests/SovereigntyTests.swift` | GPL-3.0-only | candidato |
| `apps/macos/Tests/UICapture.swift` | GPL-3.0-only | candidato |
| `core/Cargo.lock` | metadatos de resolución; licencias de cada paquete | candidato |
| `core/Cargo.toml` | MIT | candidato |
| `core/src/lib.rs` | MIT propio; anclajes externos sujetos a sus términos | revisar |
| `core/src/main.rs` | MIT | candidato |
| `core/src/runtime.rs` | MIT | candidato |
| `core/src/sovereign.rs` | MIT propio; anclajes externos sujetos a sus términos | revisar |
| `docs/es/ARCHITECTURE.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/DECISIONS.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/DEVICE_AUTHORITY.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/DISCOVERY_PROTOCOL.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/DISTRIBUTED_BACKUP_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/EPOCH_PROTOCOL.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/LEDGER_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/M4_ACCEPTANCE.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/M5_ACCEPTANCE.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/MACOS_BUILD.md` | CC-BY-SA-4.0 | rutas saneadas |
| `docs/es/MANIFESTO.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/MILESTONE_REPORT.md` | CC-BY-SA-4.0 | rutas saneadas |
| `docs/es/NETWORK.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/NETWORK_PROTOCOL.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/NETWORK_TEST_PLAN.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/NETWORK_THREAT_MODEL.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/PAIRING_PROTOCOL.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/README.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/RISKS.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/ROADMAP.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/SECURITY.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/SOVEREIGN_BACKUP_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/SOVEREIGN_RECOVERY.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/SPECIFICATION.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/SYNC_CONFLICTS.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/SYNC_EVENT_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/SYNC_PACKAGE_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/TESTING.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/THIRD_PARTY_NOTICES.md` | CC-BY-SA-4.0 propio; avisos upstream conservados | con aviso original |
| `docs/es/THREAT_MODEL.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/VAULT_FORMAT.md` | CC-BY-SA-4.0 | candidato |
| `docs/screenshots/m4-credentials-es.png` | política de marca / derechos por recurso | revisar |
| `docs/screenshots/m4-onboarding-es.png` | política de marca / derechos por recurso | revisar |
| `docs/screenshots/m4-settings-en-light.png` | política de marca / derechos por recurso | revisar |
| `docs/screenshots/m5-sovereignty-en.png` | política de marca / derechos por recurso | revisar |
| `docs/screenshots/m5-sovereignty-es.png` | política de marca / derechos por recurso | revisar |
| `recovery.html` | MIT propio + MIT upstream; BIP39 | distribución separada |
| `recovery.html.sha256` | dato generado asociado al HTML | distribución separada |
| `recovery/cli_core.py` | MIT | candidato |
| `recovery/engine.js` | MIT | candidato |
| `recovery/layout.html` | MIT | candidato |
| `recovery/style.css` | MIT | candidato |
| `recovery/ui.js` | MIT | candidato |
| `recovery_cli.py` | MIT | candidato |
| `reference/python/autarke.py` | MIT | candidato |
| `reference/python/english.txt` | MIT upstream; BIP39 | con aviso original |
| `reference/python/requirements-m5.txt` | MIT | candidato |
| `reference/python/requirements.txt` | MIT | candidato |
| `reference/python/sovereign.py` | MIT | candidato |
| `sovereign_recovery_cli.py` | MIT | candidato |
| `tests/browser_recovery.cjs` | MIT | candidato |
| `tests/build_hpke_vectors.py` | MIT | incluir |
| `tests/build_vectors.py` | MIT | candidato |
| `tests/js_recovery.cjs` | MIT | candidato |
| `tests/offline.sb` | MIT | candidato |
| `tests/offline_native.py` | MIT | candidato |
| `tests/offline_recovery.py` | MIT | candidato |
| `tests/offline_sovereignty.py` | MIT | candidato |
| `tests/test_recovery.py` | MIT | candidato |
| `tests/test_reference.py` | MIT propio; anclajes externos sujetos a sus términos | revisar |
| `tests/test_sovereign.py` | MIT propio; anclajes externos sujetos a sus términos | revisar |
| `tests/test_vault.py` | MIT | candidato |
| `tests/vectors/derivation-v1.json` | MIT | candidato |
| `tests/vectors/hpke-rfc9180-base-x25519-chacha.json` | CFRG/IRTF; origen verificado, permiso del extracto transformado pendiente | excluir de la exportación |
| `tests/vectors/hpke-autarke-base-x25519-chacha.json` | MIT | incluir |
| `tests/vectors/sovereign-m5-v1.json` | MIT | candidato |
| `tests/verify.py` | MIT | candidato |
| `tools/build_keychain_acceptance.py` | GPL-3.0-only; utilidades de app macOS | candidato |
| `tools/build_macos.py` | GPL-3.0-only; utilidades de app macOS | candidato |
| `tools/build_recovery.py` | MIT | candidato |
| `tools/build_sovereignty_acceptance.py` | GPL-3.0-only; utilidades de app macOS | candidato |
| `tools/capture_macos.py` | GPL-3.0-only; utilidades de app macOS | candidato |
| `tools/test_macos.py` | GPL-3.0-only; utilidades de app macOS | candidato |
| `tools/test_sovereignty.py` | GPL-3.0-only; utilidades de app macOS | candidato |
| `website/.gitignore` | MIT | candidato |
| `website/README.md` | CC-BY-SA-4.0 | candidato |
| `website/W0-W1.md` | CC-BY-SA-4.0 | sanear rutas |
| `website/W2.md` | CC-BY-SA-4.0 | candidato |
| `website/brand/BRAND_GUIDE.md` | CC-BY-SA-4.0 | candidato |
| `website/brand/favicon-placeholder.png` | política de marca / derechos por recurso | revisar |
| `website/brand/original/centaur.jpeg` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/README.md` | CC-BY-SA-4.0 | candidato |
| `website/brand/proposals/app-192.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/app-512.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/favicon.png` | política de marca / asset-specific rights | incluir / include |
| `website/brand/proposals/logo-horizontal-dark.png` | política de marca / asset-specific rights | incluir / include |
| `website/brand/proposals/logo-horizontal-light.png` | política de marca / asset-specific rights | incluir / include |
| `website/brand/proposals/logo-horizontal-mono.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/logo-vertical-dark.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/logo-vertical-light.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/logo-vertical-mono.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/pixel-32.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/pixel-48.png` | política de marca / asset-specific rights | incluir / include |
| `website/brand/proposals/pixel-64.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/symbol-dark.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/symbol-light.png` | política de marca / derechos por recurso | revisar |
| `website/brand/proposals/symbol-mono.png` | política de marca / derechos por recurso | revisar |
| `website/knowledge/README.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/en/FAQ.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/en/GLOSSARY.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/en/RECOVERY_GUIDE.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/en/SECURITY_GUIDE.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/en/TROUBLESHOOTING.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/en/USER_GUIDE.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/en/VIRGIL_PROMPT.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/es/FAQ.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/es/GLOSSARY.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/es/RECOVERY_GUIDE.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/es/SECURITY_GUIDE.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/es/TROUBLESHOOTING.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/es/USER_GUIDE.md` | CC-BY-SA-4.0 | candidato |
| `website/knowledge/es/VIRGIL_PROMPT.md` | CC-BY-SA-4.0 | candidato |
| `website/package-lock.json` | metadatos de resolución; licencias de cada paquete | candidato |
| `website/package.json` | MIT | candidato |
| `website/review/desktop-dark.png` | política de marca / derechos por recurso | revisar |
| `website/review/desktop-light.png` | política de marca / derechos por recurso | revisar |
| `website/review/identidad-comparativa.png` | política de marca / derechos por recurso | revisar |
| `website/review/identidad-desktop-dark.png` | política de marca / derechos por recurso | revisar |
| `website/review/identidad-desktop-light.png` | política de marca / derechos por recurso | revisar |
| `website/review/identidad-mobile-dark.png` | política de marca / derechos por recurso | revisar |
| `website/review/identidad-mobile-light.png` | política de marca / derechos por recurso | revisar |
| `website/review/mobile-dark-guide.png` | política de marca / derechos por recurso | revisar |
| `website/review/mobile-dark-menu.png` | política de marca / derechos por recurso | revisar |
| `website/review/mobile-light-guide.png` | política de marca / derechos por recurso | revisar |
| `website/review/mobile-light-menu.png` | política de marca / derechos por recurso | revisar |
| `website/scripts/build.mjs` | MIT | candidato |
| `website/scripts/check.mjs` | MIT | candidato |
| `website/sovereignty/en/a-fundamentals.md` | CC-BY-SA-4.0 | candidato |
| `website/sovereignty/en/b-self-custody.md` | CC-BY-SA-4.0 | candidato |
| `website/sovereignty/en/c-dedicated-computer.md` | CC-BY-SA-4.0 | candidato |
| `website/sovereignty/en/d-long-term-custody.md` | CC-BY-SA-4.0 | candidato |
| `website/sovereignty/en/e-privacy-by-design.md` | CC-BY-SA-4.0 | candidato |
| `website/sovereignty/es/a-fundamentals.md` | CC-BY-SA-4.0 | candidato |
| `website/sovereignty/es/b-self-custody.md` | CC-BY-SA-4.0 | candidato |
| `website/sovereignty/es/c-dedicated-computer.md` | CC-BY-SA-4.0 | candidato |
| `website/sovereignty/es/d-long-term-custody.md` | CC-BY-SA-4.0 | candidato |
| `website/sovereignty/es/e-privacy-by-design.md` | CC-BY-SA-4.0 | candidato |
| `website/src/content.mjs` | MIT código propio; CC-BY-SA-4.0 texto editorial | revisar delimitación |
| `website/src/site.css` | MIT | candidato |
| `website/website-W2.zip` | artefacto mixto | excluir |

## Entregables L0.1 / L0.1 deliverables

| Ruta / Path | SPDX | Publicación / Release |
| --- | --- | --- |
| `L0_CLOSURE.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/L0_CLOSURE.md` | CC-BY-SA-4.0 | candidato |
| `docs/licensing/PUBLICATION_FILES.txt` | CC-BY-SA-4.0 | candidato |
| `docs/licensing/SECRET_REVIEW.md` | CC-BY-SA-4.0 | candidato |

## Archivos añadidos en L0 / Files added in L0

| Ruta / Path | Condiciones / Terms | Publicación / Release |
| --- | --- | --- |
| `CONTRIBUTING.md` | CC-BY-SA-4.0 | candidato |
| `LICENSES/CC-BY-SA-4.0.txt` | Texto jurídico upstream / Upstream legal text | candidato |
| `LICENSES/GPL-3.0-only.txt` | Texto jurídico upstream / Upstream legal text | candidato |
| `LICENSES/MIT.txt` | Texto jurídico upstream / Upstream legal text | candidato |
| `LICENSING.md` | CC-BY-SA-4.0 | candidato |
| `REUSE.toml` | Metadatos SPDX / SPDX metadata | candidato |
| `TRADEMARKS.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/CONTRIBUTING.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/LICENSING.md` | CC-BY-SA-4.0 | candidato |
| `docs/es/TRADEMARKS.md` | CC-BY-SA-4.0 | candidato |
| `docs/licensing/COMPONENTS.md` | CC-BY-SA-4.0 | candidato |
| `docs/licensing/DEPENDENCIES.md` | CC-BY-SA-4.0 | candidato |
| `docs/licensing/PUBLICATION.md` | CC-BY-SA-4.0 | candidato |
| `docs/licensing/WEB_HANDOFF.md` | CC-BY-SA-4.0 | candidato |

L0.2 · `Copyright (c) 2026 Alex Lara` se aplica a las aportaciones originales cuyos derechos le correspondan. Los créditos y derechos de terceros se conservan. / The notice applies to original contributions whose rights belong to Alex Lara. Third-party credits and rights are preserved. [Inventario exacto / Exact allowlist](PUBLICATION_FILES.txt)

## G0.2 · Material de prueba y documentación / Test material and documentation

Los archivos mixtos `core/src/lib.rs`, `core/src/sovereign.rs`, `tests/test_reference.py` y `tests/test_sovereign.py` incluyen datos de conformidad de terceros con los términos indicados en los [avisos EN](../../THIRD_PARTY_NOTICES.md) y [ES](../es/THIRD_PARTY_NOTICES.md). La revisión conserva la cobertura. G0.3 sustituye los casos HKDF y HMAC por un vector propio MIT. / These mixed files include third-party conformance data under the terms recorded in the notices. The review preserves coverage. G0.3 replaces the HKDF and HMAC cases with an original MIT fixture.

| Ruta / Path | SPDX |
| --- | --- |
| `G0_2_CLOSURE.md` | CC-BY-SA-4.0 |
| `docs/es/G0_2_CLOSURE.md` | CC-BY-SA-4.0 |

## G0.3 · Cierre / Closure

| Ruta / Path | SPDX |
| --- | --- |
| `tests/vectors/hkdf-hmac-autarke.json` | MIT |
| `G0_CLOSURE.md` | CC-BY-SA-4.0 |
| `docs/es/G0_CLOSURE.md` | CC-BY-SA-4.0 |

## W2.1 · Biblioteca educativa / Educational library

| Rutas / Paths | Condiciones / Terms |
| --- | --- |
| `website/sovereignty/{es,en}/*.md` | CC-BY-SA-4.0, Copyright (c) 2026 Alex Lara para contenido original / for original content |
| `website/sovereignty/LICENSE.txt` | Texto jurídico íntegro de CC BY-SA 4.0 para incluir en ambas descargas / Complete CC BY-SA 4.0 legal text for both downloads |
| `website/W2.1.md`, `website/W2.1.en.md` | CC-BY-SA-4.0 |
| Generador y pruebas web modificados / Updated web builder and tests | MIT según las anotaciones existentes / under existing annotations |

Las fuentes citadas se enlazan para consulta y conservan sus propios términos. El JPEG maestro, las variantes pixel art de 32 y 64 columnas y las capturas quedan fuera del inventario de publicación. La variante de 48 columnas ya forma parte del sitio. / Cited sources remain under their own terms. The master JPEG, 32- and 64-column pixel variants and screenshots remain outside the publication inventory. The 48-column version is already used by the site.

## W3 · Autarké Knowledge & Virgil

Los documentos `website/knowledge/{es,en}/*.md`, la evaluación ficticia y los cierres W3 son material documental original CC-BY-SA-4.0. El generador y las comprobaciones permanecen MIT. El kit incluye las herramientas de recuperación MIT y su diccionario BIP39 con los avisos originales; las dependencias Python se identifican por sus requisitos y no se redistribuyen. La biblioteca de soberanía W2.1 conserva su propia descarga. / Original Knowledge, prompt, evaluation and closure documents use CC-BY-SA-4.0. The build and checks remain MIT. Kits include MIT recovery sources with the BIP39 wordlist and original notices. Python dependencies are listed and stay unbundled. The W2.1 sovereignty library retains its separate edition.

## W4 · Autarké Protocol Kit

`website/protocol/{es,en}/*.md` y los cierres W4 son CC-BY-SA-4.0. El ensamblado web sigue siendo MIT. El kit conserva los límites de licencia por componente y versiones originales de contratos y código. Los documentos preliminares específicos de M6 no se incluyen en el kit; su presencia previa en el inventario no cambia. / Protocol pages and W4 reports are CC-BY-SA-4.0; the web builder remains MIT. The kit preserves component licenses and source contracts/code. Dedicated preliminary M6 files stay outside the kit; their existing inventory status is unchanged.
