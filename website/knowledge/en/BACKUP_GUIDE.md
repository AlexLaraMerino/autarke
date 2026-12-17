# Backup and custody

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Content and limits {#contents}

An M5 `.autarke` contains the operational vault (including current conventional passwords, metadata, notes, trash and retained parameter sets), plus the encrypted Ledger if selected. It excludes derived passwords, phrase, private keys, signing credentials and local settings such as schedules or bookmarks. The envelope uses HPKE, a certified device signature and verification of the phrase-derived manifest. Its visible structure, size and filesystem dates are not secrets or freshness evidence.

The v1 envelope allows ciphertext up to 64 MiB + 16 bytes; the v2 local vault allows up to 16 MiB of combined JSON. The Ledger separately permits 4,096 events and 8 MiB raw. A well-formed export can exceed local restore limits. Do not rename or convert formats to evade them. An internal M4 file is not an M5 envelope; M5 can read/migrate M4 with authentication. Check historical copies with compatible tools, expected dates and content.

## Manual creation and checks {#manual}

1. In a practice M5 installation, authenticate and confirm sovereign identity is enabled. Choose whole backup or three shares, select Ledger inclusion and choose authorized destinations. Leave space: each share is nearly the size of the whole envelope.
2. Confirm publication and record each file's name, size, date and result separately. Writing does not overwrite existing files. On partial publication or conflict, preserve written files and follow [R14](RECOVERY_GUIDE.md#r14) before retry.
3. Copy to separate storage, compare SHA-256 against a trusted reference and verify structure. The digest detects a mismatch but alone does not establish provenance. Then authenticate with the fictional phrase in another empty installation or the M5 CLI; check counts and date. Restore and reopen in a separate destination before retiring an older version.
4. Keep dated versions and separate backups, phrase and documentation. Verify readability and permissions on external storage; physical USB was not tested. Independent locations reduce correlated loss while physical exposure remains.

## 2-of-3 distribution {#shares}

M5 splits the **encrypted container**, never the phrase. Each `.autarkepart` has a public set identifier, index, length and checksum. Two distinct indices from the same set and version reconstruct; three inputs are checked pairwise. The phrase is still needed for authentication and decryption. One share cannot replace a full backup and its checksum does not authenticate data against an attacker.

Drill: make A, B and C for a fictional vault. Preserve immutable copies and verify AB, AC and BC separately. Confirm matching date and counts each time. Check that the process stops with two missing shares or an unrelated set member. Distribute across separate media and locations according to risk. Keep set instructions without including the phrase.

## Scheduling and verification {#schedule}

In Sovereignty, open **Automatic local backup**, select 1–720 hours and choose **Select schedule folder**. The proposed interval is 24 hours. **Stop automatic backup** removes scheduling without deleting exports. M5 scheduling writes a whole backup with available history in a chosen folder using a local bookmark. It depends on a running app, usable session and OS authorization; an overdue backup can run after relaunch and unlock. It is not a background service with the app closed. The December 15 signed test confirmed an overdue run and controlled failure under POSIX write denial, not revocation of a bookmark token. Check that a new file exists and authenticates; a saved preference does not prove publication. Resolve pending intent via R14.

## History and retention {#history}

A Ledger object requires `frames` (an array of lowercase hex ledger frames). The optional `anchor` may be omitted or set to `null`; both mean no anchor. Compatible readers must accept both, and writers may emit either. A non-null `anchor` must satisfy the existing structural, signature and chain continuity checks. The backup must still contain the top-level `ledger` field, which may be `null`.

The Ledger records operations and references, not old passwords. No history is the default; full retention is opt-in. Limited retention accepts 1–3650 days and removes only a contiguous prefix during explicit phrase-authorized compaction. Changing policy does not itself erase prior events. Compaction leaves older copies intact. Check date, trusted head if available, and whether history was included before deciding. Sovereign history reading requires the phrase.
