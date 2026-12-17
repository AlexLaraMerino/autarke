# Third-party notices

[Español](docs/es/THIRD_PARTY_NOTICES.md) · [Index](README.md)

## L0 review · 2026-12-15

The [dependency report](docs/licensing/DEPENDENCIES.md) extends this record and identifies outstanding notices by platform. The upstream terms and original notices below are preserved. The HPKE JSON and external test anchors remain subject to their source terms. See [Licensing](LICENSING.md) for first-party materials.

## Bundled English BIP39 wordlist

`reference/python/english.txt` is an exact copy of the [official English wordlist](https://github.com/bitcoin/bips/blob/master/bip-0039/english.txt), retrieved 2026-12-10. SHA-256: `2f5eed53a4727b4bf8880d8f3f199efc90e58503646d9ff8eff3a2ed3b24dbda`.

[BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki) declares MIT licensing and attributes authorship to Marek Palatinus, Pavol Rusnak, Aaron Voisine and Sean Bowe. The copied wordlist includes no additional copyright notice. The MIT permission text is preserved below; this notice does not license Autarké's own code.

```text
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
```

## M2 dependencies

Locally inspected package metadata: bip39 2.2.0 (CC0-1.0); hkdf 0.12.4, hmac 0.12.1, sha2 0.10.9, serde 1.0.230 and serde_json 1.0.157 (MIT OR Apache-2.0); unicode-general-category 1.1.0 (Apache-2.0); cryptography 51.0.1 (Apache-2.0 OR BSD-3-Clause), cffi 2.1.1 (MIT-0), pycparser 3.12 (BSD-3-Clause). Cargo.lock and requirements.txt pin the tested versions. Preserve upstream licenses and notices when redistributing; this list does not replace full transitive dependency or Apple distribution review. P-07 remains open.

## M3 bundle

The standalone recovery.html now embeds the same English BIP39 wordlist and its upstream MIT attribution/permission notice, so the notice travels with the file. Web Crypto primitives come from the user's browser; no JavaScript cryptographic dependency is embedded. Playwright 1.58.2 and downloaded Firefox/WebKit are development-only test tools in a local cache, not runtime resources. Their installation used network downloads; release HTML never downloads them. Own-code licensing and public distribution approval remain pending.

## M4 Rust runtime dependencies

Locally inspected Cargo metadata for added AES-GCM, OS randomness, zeroization and serde derive dependencies/transitives on aarch64-apple-darwin. Cargo.lock fixes versions. Preserve upstream license texts for redistribution; this list is not distribution clearance. No additional Swift package or UniFFI generator was added.

| Package | Version | License metadata |
| --- | --- | --- |
| aead | 0.5.2 | MIT OR Apache-2.0 |
| aes | 0.8.4 | MIT OR Apache-2.0 |
| aes-gcm | 0.10.3 | Apache-2.0 OR MIT |
| cipher | 0.4.4 | MIT OR Apache-2.0 |
| ctr | 0.9.2 | MIT OR Apache-2.0 |
| getrandom | 0.2.17 | MIT OR Apache-2.0 |
| ghash | 0.5.1 | Apache-2.0 OR MIT |
| inout | 0.1.4 | MIT OR Apache-2.0 |
| libc | 0.2.191 | MIT OR Apache-2.0 |
| opaque-debug | 0.3.1 | MIT OR Apache-2.0 |
| polyval | 0.6.2 | Apache-2.0 OR MIT |
| proc-macro2 | 1.0.107 | MIT OR Apache-2.0 |
| quote | 1.0.47 | MIT OR Apache-2.0 |
| rand_core | 0.6.4 | MIT OR Apache-2.0 |
| serde_derive | 1.0.230 | MIT OR Apache-2.0 |
| subtle | 2.6.1 | BSD-3-Clause |
| syn | 3.0.10 | MIT OR Apache-2.0 |
| unicode-ident | 1.0.27 | (MIT OR Apache-2.0) AND Unicode-3.0 |
| universal-hash | 0.5.1 | MIT OR Apache-2.0 |
| zeroize | 1.9.2 | Apache-2.0 OR MIT |

## Experimental M5 dependencies

| Package | Version | License or offered terms |
| --- | --- | --- |
| [hpke](https://crates.io/crates/hpke) | 0.13.0 | MIT OR Apache-2.0 |
| [ed25519-dalek](https://crates.io/crates/ed25519-dalek) | 2.2.0 | BSD-3-Clause |
| [gf256](https://crates.io/crates/gf256) | 0.3.1 | BSD-3-Clause |
| rand / rand_chacha | 0.8.5 / 0.9.0 | MIT OR Apache-2.0 |
| [PyHPKE](https://pypi.org/project/pyhpke/) | 0.6.4 | MIT |
| [cryptography](https://pypi.org/project/cryptography/) | 46.0.7 (M5 environment) | Apache-2.0 OR BSD-3-Clause |
| [shamir-mnemonic](https://pypi.org/project/shamir-mnemonic/) | 0.3.0 | MIT |

See the Cargo lockfile and M5 Python requirements for resolution. The reference uses the pinned Trezor library interpolation API, with an upstream private symbol. Recheck it and the frozen cross-language vector before upgrading. An official HPKE vector is excerpted from [CFRG's HPKE vector corpus](https://github.com/cfrg/draft-irtf-cfrg-hpke/blob/master/test-vectors.json).

## L0.1 · HPKE provenance and redistribution

The local JSON matches one record in the [CFRG corpus pinned by RFC 9180](https://github.com/cfrg/draft-irtf-cfrg-hpke/blob/5f503c564da00b0687b3de75f1dfbdfc4079ad31/test-vectors.json), suite Base / X25519 / HKDF-SHA256 / ChaCha20Poly1305. All selected values match, including encryption record 0. Autarké selected fields and rewrote the array as a single `encryption` object. The upstream [contribution policy](https://github.com/cfrg/draft-irtf-cfrg-hpke/blob/5f503c564da00b0687b3de75f1dfbdfc4079ad31/CONTRIBUTING.md) refers to BCP 78/79 and the Trust Legal Provisions.

[TLP §3.c.iii and §8.c](https://trustee.ietf.org/documents/trust-legal-provisions/tlp-5/) provide a route for unchanged, attributed excerpts, with original notices where required. The RFC belongs to the IRTF stream, for which §8.g expressly excludes the §4 Code Components grant. Permission to distribute this transformed JSON remains unconfirmed. Keep it out of the source export until an explicit permission is obtained or a separately cleared fixture is substituted. Any substitution also requires updating the dependent Rust and Python tests.

The [dependency inventory](docs/licensing/DEPENDENCIES.md) records the verified official archives for the seven additional Rust packages and the upstream notice locations.

## L0.2 · Original HPKE fixtures

The CFRG extract described above remains a local historical fixture and is no longer used by either test suite or included in the publication inventory. Its upstream attribution remains recorded. The [replacement JSON](tests/vectors/hpke-autarke-base-x25519-chacha.json) and its [generator](tests/build_hpke_vectors.py) are original MIT-licensed Autarké Project material, Copyright (c) 2026 Alex Lara. They use the Base mode suite (0, 32, 1, 3) defined in RFC 9180. The generator derives the recipient and ephemeral IKM by hashing the literal ASCII fixture labels with SHA-256. It uses only invented info, AAD and plaintext, including a separate empty-input case. The JSON records both IKMs, the public keys, encapsulation and the inputs and ciphertext for sequence zero. PyHPKE 0.6.4 reproduces the ciphertext and opens it. Rust hpke 0.13.0 independently checks both public keys and opens the same ciphertext. No CFRG vector values are reused. [RFC 9180](https://www.rfc-editor.org/rfc/rfc9180.html)

## G0.2–G0.3 · Third-party conformance vectors

The embedded values are test data. The Rust and Python files implement the tests locally. The RFC notices govern the materials they cover. This data review leaves third-party material under its source terms. [IETF IPMC FAQ](https://www.ietf-ipm.org/faq/) · [TLP archive](https://trustee.ietf.org/documents/trust-legal-provisions/)

| Case and use in Autarké | Source, terms and decision |
| --- | --- |
| Ed25519, empty message, in [`core/src/sovereign.rs`](core/src/sovereign.rs) and [`tests/test_sovereign.py`](tests/test_sovereign.py) | Test names identify RFC 8032 §7.1 TEST 1, January 2017, Simon Josefsson and Ilari Liusvaara. The seed and signature match the first record of the July 2011 corpus credited to Bernstein, Duif, Lange, Schwabe and Yang. The original site lists `sign.input` among the four files of its Python implementation and describes its software as public domain. Credit that direct source for the two values and the RFC for the case identifier. Retention with this credit is proposed. The corpus statement leaves RFC text under its own terms. [RFC 8032](https://www.rfc-editor.org/rfc/rfc8032.html#section-7.1) · [Original software and statement](https://ed25519.cr.yp.to/software.html) · [Corpus](https://ed25519.cr.yp.to/python/sign.input) |
| BIP39, 256-bit entropy and mnemonics, in [`core/src/lib.rs`](core/src/lib.rs) and [`tests/test_reference.py`](tests/test_reference.py) | English entries 9 and 12 in Trezor python-mnemonic revision `b57a5ad77a981e743f4167ab2f7927a55c1e82a8`, 27 August 2024. Both entropy and mnemonic pairs match. The revision includes Pavol Rusnak's MIT license. Retain with the original notice reproduced below. The BIP39 wordlist notice remains separate. [vectors.json](https://github.com/trezor/python-mnemonic/blob/b57a5ad77a981e743f4167ab2f7927a55c1e82a8/vectors.json) · [LICENSE](https://github.com/trezor/python-mnemonic/blob/b57a5ad77a981e743f4167ab2f7927a55c1e82a8/LICENSE) |
| HPKE, RFC 9180 | Keep both original L0.2 cases and cross-language tests. The historical external excerpt stays outside the allowlist. |

### Original Trezor python-mnemonic MIT notice

```text
The MIT License (MIT)

Copyright (c) 2013-2016 Pavol Rusnak

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## G0.3 · Original HKDF-SHA-256 and HMAC-SHA-256 cases

[`hkdf-hmac-autarke.json`](tests/vectors/hkdf-hmac-autarke.json) contains four original Autarké Project cases under MIT, Copyright (c) 2026 Alex Lara. Inputs are public fictional ASCII labels encoded as hex. HKDF checks PRK and 42- and 64-byte OKMs, with nonempty and empty context respectively. HMAC checks a nonempty message with a short key and an empty message with a key longer than the SHA-256 block. Tests read the frozen expectations from the fixture.

PRKs and tags were frozen using `openssl mac` and OKMs using `openssl kdf` (OpenSSL 3.6.4). Apple CryptoKit reproduced all four cases with `HMAC<SHA256>` and `HKDF<SHA256>`. Rust and Python compare their results with the same JSON. The RFCs are technical specifications. The previous IETF cases were replaced throughout the history intended for publication. [RFC 5869](https://www.rfc-editor.org/rfc/rfc5869.html) · [RFC 4231](https://www.rfc-editor.org/rfc/rfc4231.html)

## W2.1 · Digital sovereignty library

The library includes original CC BY-SA 4.0 text and links to technical sources under their respective terms. The linked publications are not included in the offline edition. Their [source inventory](website/sovereignty/en/sources.md) records the references. Markdown-it 15.1.0 remains a build-time dependency pinned by the existing lockfile with HTML input disabled. W2.1 adds no dependencies. The existing brand policy applies to the centaur assets.

## W3 · Knowledge Kit

Each kit includes the original standalone recovery bundle, independent CLI/Python sources and public test fixtures. Keep the included MIT notice and this original third-party notice with the recovery tools and BIP39 wordlist. The kit lists Python requirements and ships no interpreter or third-party dependency binaries. The original Knowledge and Virgil material uses CC BY-SA 4.0. The static Web generator still uses pinned Markdown-it at build time only.

## W4 · Protocol Kit

The preservation kit carries the locked Cargo manifest, Python requirements, recovery sources, original fixtures and the attributed English BIP39 wordlist. It redistributes neither dependency binaries nor toolchains. Documentation, MIT code and GPL-3.0-only application sources retain their respective licenses. The previous external HPKE fixture and superseded HKDF/HMAC cases remain excluded.
