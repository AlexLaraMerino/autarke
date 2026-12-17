# Architecture and boundaries

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Explanation and decisions.** Layers use versioned formats so a reader can work independently of the UI or provider. The derivation contract is separate from storage and presentation. Python reference and M3 HTML verify parts of that contract without calling the native application.

## Flow and trust relationships {#flow}

```text
OS CSPRNG → entropy[32] ↔ BIP39[24]
                 ├─ Password → domain-v1 + username + revision + profile → ASCII
                 ├─ Vault → fresh salt + nonce → authenticated vault.bin
                 └─ Authority / Backup / History → M5 identity
                      Authority → certifies fresh device signer
                      signer + public recipient keys → .autarke / Ledger
                      .autarke → ciphertext split → .autarkepart × 3
                      phrase + whole envelope or valid pair → authenticated recovery
```

Swift owns authorization, authentication, file replacement and presentation. The C ABI bounds inputs and returns buffers with explicit release. Rust implements the cryptographic contract. Keychain holds operational keys and the device seed inside the OS boundary. A POSIX filesystem can truncate, alter or restore snapshots and has no cryptographic authority. External services decide whether to accept a password; local rotation requires manual confirmation. Independent HTML/CLI run locally and need authentic source or binaries.

## Independent compatibility {#interop}

Compare your results with intermediate public vectors before implementing encrypted formats. A partial profile cannot establish whole-application compatibility. Preserve exact parameters, versions, notices and tools. [Formats](formats.md) · [Verification](verification.md).
