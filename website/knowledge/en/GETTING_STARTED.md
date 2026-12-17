# Getting started

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Experimental setup {#scope}

Prepare a disposable environment and fictional data. Native M4/M5 were tested on an arm64 Mac with macOS 27.0.1. The minimum build target is macOS 14, but execution on the minimum and on Intel was not verified. Preserve any existing vault. For an authorized development installation, follow `MACOS_BUILD.md` in the source tree. M5 requires sovereign build mode and an authorized profile with user-selected file access and app-scoped bookmarks. The ad hoc preview does not validate real Keychain custody. Do not delete profiles or vaults to resolve an installation error.

## Create and verify an identity {#enroll}

1. Open an empty experimental installation and choose to create an identity. The system generates 256 bits of randomness and presents 24 read-only English BIP39 words.
2. Record the order on practice media and confirm words 1, 12 and 24. Avoid photographing or syncing phrases. Explicitly authorize the empty vault and system authentication.
3. Set language, appearance and timers if needed. Add a fictional credential and verify that it reads back. Lock, reopen with macOS authentication and confirm the expected set appears.
4. In M5, enable sovereign identity with the phrase and required authentication, then make and authenticate a [practice backup](BACKUP_GUIDE.md). If an existing vault appears, authorization fails or the result is unfamiliar, stop and consult [troubleshooting](TROUBLESHOOTING.md).
