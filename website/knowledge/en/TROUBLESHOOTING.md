# Troubleshooting by symptom

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Preserve first {#preserve}

Keep originals and record version, platform, symptom and sanitized message. Work on copies. Erasing a vault, reset or key deletion is not a first step. For suspected exposure use [incident response](INCIDENT_RESPONSE.md).

## D01 · Installation rejected {#d01}

- **Causes** · Incompatible signing, profile, platform or version
- **Question** · Is this an authorized development build for this Mac?
- **Nondestructive check** · Check version, build type and signing against MACOS_BUILD.md
- **Procedure** · Use a correct experimental installation in a separate destination
- **Expected result** · Authorized build opens and original vault stays intact
- **Alternative** · M3 HTML/CLI for derivation
- **Stop condition** · Stop on profile rejection by Gatekeeper or macOS; keep protections enabled
- **Reference** · [GETTING_STARTED.md#scope](GETTING_STARTED.md#scope)

## D02 · Authentication cancelled or denied {#d02}

- **Causes** · Lock, noninteractive context or cancellation
- **Question** · Did macOS prompt? Is the Mac locked?
- **Nondestructive check** · Check visible state and record code without dumps
- **Procedure** · Unlock macOS and retry in a trusted interactive session
- **Expected result** · Access succeeds or locked state is preserved
- **Alternative** · Use a separate empty installation with authenticated copy
- **Stop condition** · Stop at unexpected prompts or repeated denial
- **Reference** · [SECURITY_GUIDE.md#local](SECURITY_GUIDE.md#local)

## D03 · Missing or duplicate Keychain item {#d03}

- **Causes** · Wrong signing, absent item or partial stage
- **Question** · Was enrollment staged? Which milestone?
- **Nondestructive check** · Identify version and whether resume is offered
- **Procedure** · Apply R13 and R14 if relevant with the same identity
- **Expected result** · Authenticated match or rejection preserving data
- **Alternative** · R01 in separate environment with valid backup
- **Stop condition** · Stop on unbound duplicate; keep Keychain items intact
- **Reference** · [RECOVERY_GUIDE.md#r13](RECOVERY_GUIDE.md#r13)

## D04 · Unexpected lock or clipboard state {#d04}

- **Causes** · Idle timeout, sleep or other clipboard content
- **Question** · Did OS lock? Did the app still own the copy?
- **Nondestructive check** · Check timers and simulate only with fictional text
- **Procedure** · Authenticate after reopening and check settings
- **Expected result** · App unlocks again; no global clipboard clearing is inferred
- **Alternative** · Repeat rehearsal in a simple session
- **Stop condition** · Stop if device or clipboard manager is suspect
- **Reference** · [USER_GUIDE.md#maintenance](USER_GUIDE.md#maintenance)

## D05 · Vault will not open {#d05}

- **Causes** · Wrong identity, damaged data or authorization failure
- **Question** · Was it a local vault or M5 export?
- **Nondestructive check** · Preserve copies and record schema, size and last access
- **Procedure** · Authenticate normally and use R13 or check a separate M5 copy
- **Expected result** · Authentic state opens or fails without replacement
- **Alternative** · R01/R11 depending on materials
- **Stop condition** · Stop on unknown format or cryptographic failure
- **Reference** · [RECOVERY_GUIDE.md#r11](RECOVERY_GUIDE.md#r11)

## D06 · Different derived password {#d06}

- **Causes** · Different domain, www choice, username, revision, profile or phrase
- **Question** · Do canonical domain and username bytes match?
- **Nondestructive check** · Read preview and compare with retained metadata offline
- **Procedure** · Use exact parameters via R07–R10
- **Expected result** · Fictional vector reproduces its output
- **Alternative** · Official service recovery
- **Stop condition** · Stop if service may lock out attempts; never automate guesses
- **Reference** · [USER_GUIDE.md#deterministic](USER_GUIDE.md#deterministic)

## D07 · Uncertain service-side change {#d07}

- **Causes** · Interruption before revision confirmation
- **Question** · Did the service confirm? Is there a legitimate verification route?
- **Nondestructive check** · Preserve previous and candidate revisions, record time without secrets
- **Procedure** · Verify at legitimate service before confirming or cancelling
- **Expected result** · Local revision reflects verified service change
- **Alternative** · R09 and official recovery
- **Stop condition** · Stop if you cannot safely distinguish the two revisions
- **Reference** · [RECOVERY_GUIDE.md#r09](RECOVERY_GUIDE.md#r09)

## D08 · Truncated or mismatched backup {#d08}

- **Causes** · Invalid file, version mismatch or wrong phrase
- **Question** · Does structural checking or authentication fail?
- **Nondestructive check** · Check copy, size and known digest
- **Procedure** · R11/R12 on copy without editing headers
- **Expected result** · Valid copy authenticates or rejects without import
- **Alternative** · Try earlier backup or valid pair
- **Stop condition** · Stop if only option is skipping a check
- **Reference** · [RECOVERY_GUIDE.md#r12](RECOVERY_GUIDE.md#r12)

## D09 · Incompatible shares {#d09}

- **Causes** · Different set, repeated index or damaged checksum
- **Question** · Is there a same-set pair?
- **Nondestructive check** · Compare set identifier and index without opening content
- **Procedure** · R02/R04 with matching pair then authenticate
- **Expected result** · Reconstructed authenticated envelope or rejection
- **Alternative** · Whole backup or older version
- **Stop condition** · Stop if only one share and no container remain
- **Reference** · [RECOVERY_GUIDE.md#r02](RECOVERY_GUIDE.md#r02)

## D10 · Destination space or permission failure {#d10}

- **Causes** · Unavailable bookmark, ENOSPC, permission or existing file
- **Question** · How many paths confirmed and is intent pending?
- **Nondestructive check** · Check space, permission and names without touching existing files
- **Procedure** · Resolve intent via R14; choose authorized destination with space
- **Expected result** · No existing file overwritten; confirmation per output
- **Alternative** · Preserve written files and switch destination after resolution
- **Stop condition** · Stop on conflict or unverified partial state
- **Reference** · [RECOVERY_GUIDE.md#r14](RECOVERY_GUIDE.md#r14)

## D11 · Schedule wrote no file {#d11}

- **Causes** · App closed, locked, not due, missing permission or pending intent
- **Question** · Was there authenticated unlock and usable destination?
- **Nondestructive check** · Check last success, real time and notices
- **Procedure** · Relaunch, authenticate and confirm actual publication
- **Expected result** · Overdue file appears only under conditions and authenticates
- **Alternative** · Controlled manual backup after intent is resolved
- **Stop condition** · Stop on destination errors or conflicting intent
- **Reference** · [BACKUP_GUIDE.md#schedule](BACKUP_GUIDE.md#schedule)

## D12 · Interrupted migration or import {#d12}

- **Causes** · Uncommitted stage, cancellation or process termination
- **Question** · Can you reopen prior state and identify the attributable stage?
- **Nondestructive check** · Do not delete candidates or keys; locate original source
- **Procedure** · R14: resume only the same verified authorized operation
- **Expected result** · New valid state or prior state retained
- **Alternative** · R01 in separate empty install
- **Stop condition** · Stop on signing, key or stage mismatch
- **Reference** · [RECOVERY_GUIDE.md#r14](RECOVERY_GUIDE.md#r14)

## D13 · Ledger absent or shorter {#d13}

- **Causes** · Not included, prospective policy, authorized cut or old backup
- **Question** · What date and trusted head do you expect?
- **Nondestructive check** · Compare policy and head with a trusted copy
- **Procedure** · Authenticate using phrase and distinguish parameter revisions from Ledger
- **Expected result** · Retained events authenticate or the mismatch is documented
- **Alternative** · Another authenticated version with Ledger included
- **Stop condition** · Stop on unexpected head; do not compact as diagnosis
- **Reference** · [BACKUP_GUIDE.md#history](BACKUP_GUIDE.md#history)

## D14 · Recovery tool won't start {#d14}

- **Causes** · Browser lacks Web Crypto, CLI lacks TTY or M5 dependencies missing
- **Question** · Are you using M3 or M5? Was the file opened locally?
- **Nondestructive check** · Check SHA-256, secret-free --help and environment
- **Procedure** · Use the proper R17 tool and fictional vector
- **Expected result** · Tool operates without uploading and accepts its expected format
- **Alternative** · Another verified compatible implementation
- **Stop condition** · Stop if tool requests uploads or ignores errors
- **Reference** · [RECOVERY_GUIDE.md#r17](RECOVERY_GUIDE.md#r17)
