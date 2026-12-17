# Recovery guide

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Decide before touching the vault {#triage}

Fictional drills only. First copy material and preserve any accessible installation. If compromise is suspected, use [incident response](INCIDENT_RESPONSE.md). With phrase and whole file, see [R01](#r01); with shares, check [R02–R04](#r02); with phrase and only parameters, see [R07](#r07). Without phrase distinguish [working device](#r05) from [lost device](#r06). File problems go to [R11](#r11); Keychain or transaction issues to [R13–R14](#r13). The [matrix](RECOVERY_MATRIX.md) maps material to outcomes. Work on copies, restore separately and avoid testing on the only vault. Valid structure is not an authenticated restore.

## R01 · Lost computer, whole backup {#r01}

With matching phrase and .autarke, use a copy in an empty experimental Mac installation. Verify, review date and counts, re-enter phrase and authorize restore. Reopen and check entries and included history. A new device key is enrolled. Stop on an existing vault or failed authentication.

## R02 · Lost computer, two parts {#r02}

Collect two .autarkepart files from the same set with distinct indices. Reconstruct and authenticate with the phrase; follow R01 once verified. If supplying three, all pairs must agree. Stop on foreign, repeated or damaged parts.

## R03 · One missing part {#r03}

Preserve the other two. Verify the pair and authenticate with the phrase. From a recovered or operational installation, make a new backup and set and rehearse its pairs before retiring older versions. Do not mix the new shares with the old ones.

## R04 · Two missing parts {#r04}

A single share cannot reconstruct. Look for another compatible share, the whole container, an older backup or an authorized device. Even with the phrase, stop if only one share exists. If you have deterministic parameters, see R07.

## R05 · Lost phrase, working device {#r05}

Preserve access and the vault. Authenticate normally and use only authorized local viewing for available entries. Plan manual migration to a new identity in a separate tested installation, keeping the old one. Review and change credentials at legitimate services as appropriate. An already-enabled M5 device can make a backup for the old identity, which still needs its phrase. Restore, certifying a new device, sovereign history reads and authorized cuts require the matching phrase. Do not extract protected keys or promise phrase recovery.

## R06 · Phrase and device lost {#r06}

Without phrase and usable device, M5 backups do not grant access. Look for legitimate independent copies or recover accounts through their providers. Do not pay or share materials with anyone promising decryption without prerequisites.

## R07 · Phrase without backup {#r07}

With canonical domain, exact UTF-8 username, revision and profile per entry, derive locally via R17. Only identifiable deterministic passwords are recovered. Lists, conventional passwords, history, notes and settings do not reappear. If parameters are missing, see R09/R10.

## R08 · Lost conventional password {#r08}

Find the entry in an operational vault, trash or authenticated copy containing it. Verify date and record without overwriting the current vault. Without a copy, use the service's recovery/change process: the phrase and Ledger do not regenerate it.

## R09 · Unknown revision {#r09}

Consult encrypted historical parameters, a dated backup or your own nonsensitive record. Distinguish local revision from the confirmed service change. Compare candidate parameters offline with an authorized known result. If it cannot be identified, use official service recovery and avoid automated or repeated attempts.

## R10 · Unknown domain or username {#r10}

Find the canonical domain and derivation username in an accessible vault or retained metadata, not just display fields. Preserve bytes, spaces, ports and subdomain. Identify the username using authorized local records or your own account. If ambiguous, do not guess against live sites.

## R11 · Damaged backup {#r11}

Preserve the original and record size and date. Inspect a copy and compare with a trusted digest if available. Then check structure and authentication in the compatible tool. Try other copies or valid pairs. Stop on limits, truncation or failed authentication; do not edit headers, skip checks or promise repair.

## R12 · Backup and phrase mismatch {#r12}

Preserve both materials. Review version, set, error and date without disclosing content. Check the correct identity phrase in the trusted local tool. Manifest, AEAD or schema failure blocks restore. Do not replace a vault or automatically discard a backup.

## R13 · Keychain failure {#r13}

Distinguish cancellation, locked session, wrong signing/entitlements and missing items. M4 phrase-based repair authenticates the existing vault first; stop on mismatch. In M5 an attributable stage supports enrollment resume (R14). If access is lost and a usable backup exists, use a separate empty installation. Do not delete entries, force access or call an unbound duplicate repairable.

## R14 · Critical interruption {#r14}

Lock if appropriate and preserve vault, stage and confirmed files. Reopen, authenticate and verify the last committed state. M4 keeps the prior state before replacement; after replacement, reopen to check actual state. In M5 retry original migration or verify original backup and choose resume enrollment when offered; re-enter phrase and authorize macOS. Stage and protected entries must match. For partial export, reselect all expected files and confirm only when digests match. Alternatively record interruption with phrase and authentication; this leaves external files in place. Stop on an unbound duplicate, conflict or incomplete copy.

## R15 · Project disappears {#r15}

Use already preserved specifications, tools, dependencies, licenses and vectors. Verify provenance against an independent reference and reproduce a fictional vector first. Separate M3 HTML/CLI from M5 recovery. Without compatible components, preserve originals and consult DATA_PORTABILITY before attempting conversion.

## R16 · Incompatible OS {#r16}

Use M3 HTML in a verified browser with Web Crypto and the CLI in a prepared terminal; for M5 use the Python reference with pinned dependencies on a verified compatible environment. Rust is a source engine/reference, not a GUI. Do not assume a Windows, Linux or mobile app or a native restore from Python.

## R17 · Recovery without official app {#r17}

M3: open verified recovery.html via file:// on a trusted offline browser, enter the fictional vector's exact parameters and compare. You can also run python3 recovery_cli.py --lang en from the project root in a TTY; use the test vector and check the canonical preview. Enter at the result gate discards it; SHOW displays it in terminal. M5: from a root with prepared dependencies, run build/m5-python/bin/python sovereign_recovery_cli.py --lang en in a TTY. Enter 1, 2 or 3 fixture paths and then the fictional phrase; verify date and counts. Enter without SHOW avoids JSON display. The tool verifies and can show data, but cannot restore a native vault or write an export. Executable Python and Rust references are documented in TESTING.md. M3 HTML cannot open .autarke or interpret .autarkepart. Stop if environment, version, structure or authentication does not match.

## Evidence {#evidence}

See `SOVEREIGN_RECOVERY.md`, `M4_ACCEPTANCE.md`, `M5_ACCEPTANCE.md` and `TESTING.md` in the source tree. The 2026-12-15 interactive section supersedes earlier pending notes. [Backups](BACKUP_GUIDE.md) · [Status](FEATURE_STATUS.md).
