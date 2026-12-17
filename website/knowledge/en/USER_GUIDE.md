# User guide

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Operating model {#basics}

Autarké combines deterministic derivation with an encrypted local vault for credentials and notes. Derivation runs offline and the vault is still needed for conventional passwords and parameters pointing to deterministic ones. M4/M5 are experimental. The user is responsible for backups and restore drills. Bitcoin is not involved in derivation, and a wallet phrase should remain separate. Follow [getting started](GETTING_STARTED.md) before using fictional data.

## Deterministic credentials {#deterministic}

Keep `autarke/v1`, canonical domain, exact UTF-8 username (may be empty), revision (1–4294967295) and profile. The phrase does not recover forgotten parameters. Display name, notes and descriptive URL do not participate. The domain retains subdomains and valid explicit ports, including explicit defaults. HTTP(S) scheme, path, query and fragment are removed under domain-v1; preserve the canonical preview. Removing `www.` is optional and happens once. Leave the option off when reusing the canonical domain. Username preserves spaces and distinct Unicode byte sequences even if they look identical. Serialization limits count bytes (up to 1024 for username), not displayed characters.

| Profile | Result |
| --- | --- |
| `standard-v1` | 24 ASCII, upper, lower, digit and symbol |
| `extended-v1` | 32, same classes |
| `compatible-v1` | 16 alphanumerics with all three classes |
| `pin-v1` | 6 digits with leading zeros preserved; requires service-side attempt limits |

Exercise: use the first entry in the public `tests/vectors/derivation-v1.json` from the source repository. Reproduce its parameters in [R17](RECOVERY_GUIDE.md#r17) and compare the result locally with the fixture expectation. Do not try results against an external service.

## Conventional credentials {#conventional}

Create or edit a conventional entry and enter an existing fictional password in its local field, or generate a random one (8–128, default 24 using all groups; at least one group is required). Entering existing passwords is manual. Do not assume a bulk importer. The encrypted vault stores the value, which is recovered only through an accessible vault or a copy containing it. The phrase cannot regenerate a random choice.

## Change a password {#rotation}

1. For a deterministic entry, prepare the next revision in the renewal view while preserving the previous one.
2. Simulate the external change in a drill. In the workflow design, the user performs and verifies the change at the service before confirming the local revision. Autarké does not contact the service.
3. If the previous password remains in effect and no change occurred, cancel. If the external outcome is uncertain, do not confirm blindly: preserve candidate revisions, verify through legitimate service channels and consult [R09](RECOVERY_GUIDE.md#r09).
4. After confirming, use prior revisions if retained. Restoring a local revision does not change the service's accepted password.

## Organization and local protection {#maintenance}

Search entries and manage favorites, notes and metadata. Changing derivation parameters can change output. Trash allows restoration while an entry remains there. Verify a copy before purging and stop if it would destroy the only copy of a value. Local deletion does not erase exports, older backups or copies retained by the OS. Distinguish an entry's encrypted parameter history from the [M5 Ledger](BACKUP_GUIDE.md#history).

Local Keychain requires user presence and system authentication (Touch ID where available). Manual or idle lock, screen lock and sleep end access; losing focus alone does not. Defaults are 300 s idle timeout and 30 s clipboard expiry while still app-owned. Ranges are 30–3600 s idle and 10–300 s clipboard. Memory erasure and clearing other clipboard histories are not guaranteed.
