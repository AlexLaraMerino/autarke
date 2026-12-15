<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
# Autarké L0.2 · Final licensing closure

[Español](docs/es/L0_CLOSURE.md) · 15 December 2026

G0.3 updates Git status and replaces the external HKDF and HMAC cases. [G0 closure](G0_CLOSURE.md)

G0.2 supersedes the publication and Git status below. The public security mailbox is established, and the original source tree is recorded under the GitHub privacy identity. [G0.2 closure](G0_2_CLOSURE.md)

**Autarké Project** is the public project name. The owner confirmed `Copyright (c) 2026 Alex Lara` for original contributions whose rights belong to Alex Lara. The MIT notice and first-party SPDX metadata reflect this confirmation. Third-party terms and credits remain intact, including the BIP39 notice embedded in the offline recovery tool. [Licensing](LICENSING.md) · [Components](docs/licensing/COMPONENTS.md) · [Dependencies](docs/licensing/DEPENDENCIES.md) · [Third-party notices](THIRD_PARTY_NOTICES.md)

**Visual identity.** The owner confirmed that the original centaur was generated in ChatGPT from their instructions and successive design iterations. The provenance record identifies the preserved master JPEG and the existing W2 adaptations. The source allowlist carries the two horizontal logos, favicon and 48-column pixel art used by W2. Their bytes and all website files were left untouched. The European terms allocate Output rights between the user and OpenAI to the extent permitted by law. Copyright may protect qualifying original human contributions. Trademark registration and exclusivity are unclaimed, and the exact account and terms version at generation were unverified. [Brand policy and provenance](TRADEMARKS.md)

**HPKE.** Two original MIT fixtures replace the CFRG extract in the Rust and Python tests. The cases use fictitious inputs with RFC 9180 Base mode, X25519, HKDF-SHA256 and ChaCha20-Poly1305. The generator and JSON document the derivation labels, inputs, public keys, encapsulation and ciphertext. PyHPKE 0.6.4 reproduces, encrypts and decrypts the cases. The independent Rust hpke 0.13.0 implementation checks both public keys and decrypts the same ciphertext. The old extract stays local. Both frozen derivation v1 and M5 fixtures matched their pre-change SHA-256 digests. Only test code changed in Rust and Python. [Fixture](tests/vectors/hpke-autarke-base-x25519-chacha.json) · [Generator](tests/build_hpke_vectors.py)

## Regression on the exact source allowlist

| Check | Result |
| --- | --- |
| Rust default and Sovereign | 8 default tests and 17 Sovereign unit tests passed |
| Sovereign offline runner | 10 Python/Rust tests and native Swift filesystem/FFI scenarios passed under the existing offline harness |
| Python and JS recovery | 40 Python tests, 4,875 Rust/Python cases per implementation and JS cross-language and recovery cases passed |
| gf256 documentation | With `sovereign`, the generated `sovereign::interpolation` example fails with E0433, unresolved `shamir`. With `sovereign,gf256/thread-rng`, it passes. That flag exposes the default upstream module referenced by the example. This reproduces the known documentation issue. The production feature configuration remains unchanged. |
| Web | `npm ci`, `npm run build` and `npm test` worked with only allowlisted source assets. Checks covered 57 HTML pages, 2,184 local references, 56 reciprocal language links and 20 contrast pairs. |

## Publication status

The final allowlist contains **182 paths**. Build outputs, provisioning profiles, private data, the historical HPKE extract, captures and unused brand variants remain local. The source copy has no Git history to audit. [Exact inventory](docs/licensing/PUBLICATION_FILES.txt) · [Secret review](docs/licensing/SECRET_REVIEW.md)

The GitHub publication gate still requires the designated security contact, independent review and separate authorization. Review the remaining third-party test anchors and finalize notices for any dependencies actually redistributed. Vercel build settings were validated with `website/` as root and `dist` as output. A public build and license integration remain with W2. The current build emits `noindex, nofollow`. The macOS channel and GPL compliance for binaries can be resolved before binary publication. No repository, commit, push, deployment or publication was made. M6 remains paused. [Publication review](docs/licensing/PUBLICATION.md) · [Web handoff](docs/licensing/WEB_HANDOFF.md)
