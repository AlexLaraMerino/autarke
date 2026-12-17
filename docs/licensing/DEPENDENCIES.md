<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
# Dependencias y avisos / Dependencies and notices

L0 · 2026-12-15 · [Avisos ES](../es/THIRD_PARTY_NOTICES.md) · [Notices EN](../../THIRD_PARTY_NOTICES.md) · [Publicación / Release](PUBLICATION.md)

Inventario de versiones bloqueadas e instaladas. Para distribuir fuentes vendorizadas o binarios, conservar avisos originales y resolver las condiciones por plataforma, features y artefacto. / Inventory of locked and installed versions. To distribute vendored sources or binaries, preserve original notices and verify obligations per target, feature set and artifact.

## Rust

Se enumeran las 85 dependencias de `core/Cargo.lock` y la entrada local. El lockfile incluye dependencias opcionales, de compilación y de plataformas distintas. El entorno de referencia de macOS usa `runtime` o `sovereign`, según el script, con los valores por defecto desactivados para la compilación oficial. La columna macOS arm64 se comprobó con Cargo tree, sin red, sobre el lockfile y ambos perfiles, incluidos sus paquetes de compilación. Se resolvieron 43 dependencias para runtime y 72 para sovereign. La copia de benchmark añade únicamente el paquete local experimental `autarke-share-bench 0.1.0` y queda excluida. / The table covers the complete lockfile, including target-specific, optional and build dependencies. Both macOS feature graphs were resolved with Cargo tree using the lockfile offline. Entries outside those graphs remain in the table for release planning. The benchmark lock adds only a local experimental package, excluded with `build/`.

Para las alternativas MIT o Apache-2.0, puede elegirse MIT cuando esté ofrecida y se conserven sus avisos. Apache-2.0 requiere su texto y avisos aplicables y es compatible con GPLv3 en los términos correspondientes. Para `unicode-ident` y `unicode-normalization`, Unicode-3.0 se suma a la alternativa elegida. Conserva los avisos BSD, CC0 y demás expresiones aplicables. En el destino UEFI, `r-efi` ofrece MIT o Apache-2.0 además de LGPL-2.1-or-later; verificar la alternativa y el aviso del código distribuido. La compatibilidad CC BY-SA 4.0–GPLv3 es unidireccional para adaptaciones elegibles; no cambia el modelo documental de Autarké. [Creative Commons](https://creativecommons.org/share-your-work/licensing-considerations/compatible-licenses/). Las expresiones con barras se conservan según la declaración heredada. / For genuine dual-license alternatives, MIT is an available option where its notices travel with the work. Preserve applicable Apache NOTICE, BSD, CC0 and Unicode terms. Package declarations alone do not validate bundled assets or licensing for every file.

**L0.1.** Se verificaron los siete paquetes contra el SHA-256 de Cargo.lock. Para distribuir dependencias, conservar los avisos originales y resolver el grafo para la tripleta de destino y las features efectivas, incluidas las dependencias de compilación. / All seven packages matched Cargo.lock SHA-256. Before redistributing dependencies, retain upstream notices and resolve the graph for the actual target and features, including build dependencies.

| Crate | Versión / Version | Relación / Role | macOS arm64 | Licencia declarada / Declared license | Evidencia / Evidence |
| --- | --- | --- | --- | --- | --- |
| `aead` | 0.5.2 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `aes` | 0.8.4 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `aes-gcm` | 0.10.3 | Directa / Direct | runtime, sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `autarke-core` | 0.1.0 | Propio / First-party | runtime, sovereign | MIT (L0) | LICENSING.md |
| `base64ct` | 1.8.3 | Transitiva / Transitive | — | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `bip39` | 2.2.0 | Directa / Direct | runtime, sovereign | CC0-1.0 | Cargo.toml local · LICENSE |
| `bitcoin_hashes` | 0.13.1 | Transitiva / Transitive | runtime, sovereign | CC0-1.0 | Cargo.toml local · Aviso de origen pendiente / Upstream notice pending |
| `block-buffer` | 0.10.4 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `cfg-if` | 1.0.5 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `chacha20` | 0.9.1 | Transitiva / Transitive | sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `chacha20poly1305` | 0.10.1 | Transitiva / Transitive | sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `cipher` | 0.4.4 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `const-oid` | 0.9.6 | Transitiva / Transitive | — | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `cpufeatures` | 0.2.17 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `crypto-common` | 0.1.7 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `ctr` | 0.9.2 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `curve25519-dalek` | 4.1.3 | Transitiva / Transitive | sovereign | BSD-3-Clause | Cargo.toml local · LICENSE |
| `curve25519-dalek-derive` | 0.1.1 | Transitiva / Transitive | — | MIT OR Apache-2.0 | [Paquete oficial verificado / Verified official crate](https://static.crates.io/crates/curve25519-dalek-derive/curve25519-dalek-derive-0.1.1.crate) · `LICENSE-APACHE`, `LICENSE-MIT` |
| `darling` | 0.12.4 | Transitiva / Transitive | sovereign | MIT | Cargo.toml local · LICENSE |
| `darling_core` | 0.12.4 | Transitiva / Transitive | sovereign | MIT | Cargo.toml local · LICENSE |
| `darling_macro` | 0.12.4 | Transitiva / Transitive | sovereign | MIT | Cargo.toml local · LICENSE |
| `der` | 0.7.10 | Transitiva / Transitive | — | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `digest` | 0.10.7 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `ed25519` | 2.2.3 | Transitiva / Transitive | sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `ed25519-dalek` | 2.2.0 | Directa / Direct | sovereign | BSD-3-Clause | Cargo.toml local · LICENSE |
| `evalexpr` | 6.6.0 | Transitiva / Transitive | sovereign | MIT | Cargo.toml local · LICENSE |
| `fiat-crypto` | 0.2.9 | Transitiva / Transitive | — | MIT OR Apache-2.0 OR BSD-1-Clause | [Paquete oficial verificado / Verified official crate](https://static.crates.io/crates/fiat-crypto/fiat-crypto-0.2.9.crate) · `COPYRIGHT`, `LICENSE-APACHE`, `LICENSE-BSD-1`, `LICENSE-MIT` |
| `fnv` | 1.0.7 | Transitiva / Transitive | sovereign | Apache-2.0 / MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `generic-array` | 0.14.7 | Transitiva / Transitive | runtime, sovereign | MIT | Cargo.toml local · LICENSE |
| `getrandom` | 0.2.17 | Directa / Direct | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `getrandom` | 0.3.4 | Directa / Direct | — | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `gf256` | 0.3.1 | Directa / Direct | sovereign | BSD-3-Clause | Cargo.toml local · LICENSE.md |
| `gf256-macros` | 0.3.0 | Transitiva / Transitive | sovereign | BSD-3-Clause | Cargo.toml local · Aviso de origen pendiente / Upstream notice pending |
| `ghash` | 0.5.1 | Transitiva / Transitive | runtime, sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `hex-conservative` | 0.1.2 | Transitiva / Transitive | runtime, sovereign | CC0-1.0 | Cargo.toml local · LICENSE |
| `hkdf` | 0.12.4 | Directa / Direct | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `hmac` | 0.12.1 | Directa / Direct | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `hpke` | 0.13.0 | Directa / Direct | sovereign | MIT/Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `ident_case` | 1.0.1 | Transitiva / Transitive | sovereign | MIT/Apache-2.0 | Cargo.toml local · LICENSE |
| `inout` | 0.1.4 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `itoa` | 1.0.19 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `libc` | 0.2.191 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `memchr` | 2.8.4 | Transitiva / Transitive | runtime, sovereign | Unlicense OR MIT | Cargo.toml local · COPYING, LICENSE-MIT |
| `opaque-debug` | 0.3.1 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `pkcs8` | 0.10.2 | Transitiva / Transitive | — | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `poly1305` | 0.8.0 | Transitiva / Transitive | sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `polyval` | 0.6.2 | Transitiva / Transitive | runtime, sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `ppv-lite86` | 0.2.21 | Transitiva / Transitive | sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `proc-macro2` | 1.0.107 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `quote` | 1.0.47 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `r-efi` | 5.3.0 | Transitiva / Transitive | — | MIT OR Apache-2.0 OR LGPL-2.1-or-later | [Paquete oficial verificado / Verified official crate](https://static.crates.io/crates/r-efi/r-efi-5.3.0.crate) · [README y AUTHORS upstream / upstream README and AUTHORS](https://github.com/r-efi/r-efi/tree/97b55bed1c2c91dcbf787674849f05337ff80b33), avisos sin copiar en el crate / notices absent from crate |
| `rand` | 0.8.5 | Directa / Direct | sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `rand_chacha` | 0.3.1 | Directa / Direct | sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `rand_chacha` | 0.9.0 | Directa / Direct | sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `rand_core` | 0.6.4 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `rand_core` | 0.9.5 | Transitiva / Transitive | sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `rustc_version` | 0.4.1 | Transitiva / Transitive | sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `semver` | 1.0.28 | Transitiva / Transitive | sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `serde` | 1.0.230 | Directa / Direct | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `serde_core` | 1.0.230 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `serde_derive` | 1.0.230 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `serde_json` | 1.0.157 | Directa / Direct | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `sha2` | 0.10.9 | Directa / Direct | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `signature` | 2.2.0 | Transitiva / Transitive | sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `spki` | 0.7.3 | Transitiva / Transitive | — | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `strsim` | 0.10.0 | Transitiva / Transitive | sovereign | MIT | Cargo.toml local · LICENSE |
| `subtle` | 2.6.1 | Transitiva / Transitive | runtime, sovereign | BSD-3-Clause | Cargo.toml local · LICENSE |
| `syn` | 1.0.109 | Transitiva / Transitive | sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `syn` | 2.0.119 | Transitiva / Transitive | sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `syn` | 3.0.10 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `tinyvec` | 1.13.3 | Transitiva / Transitive | runtime, sovereign | Zlib OR Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE.md, LICENSE-MIT.md, LICENSE-ZLIB.md |
| `typenum` | 1.20.1 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE, LICENSE-APACHE, LICENSE-MIT |
| `unicode-general-category` | 1.1.0 | Directa / Direct | runtime, sovereign | Apache-2.0 | Cargo.toml local · LICENSE |
| `unicode-ident` | 1.0.27 | Transitiva / Transitive | runtime, sovereign | (MIT OR Apache-2.0) AND Unicode-3.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT, LICENSE-UNICODE |
| `unicode-normalization` | 0.1.26 | Transitiva / Transitive | runtime, sovereign | (MIT OR Apache-2.0) AND Unicode-3.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT, LICENSE-UNICODE |
| `universal-hash` | 0.5.1 | Transitiva / Transitive | runtime, sovereign | MIT OR Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `version_check` | 0.9.5 | Transitiva / Transitive | runtime, sovereign | MIT/Apache-2.0 | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `wasi` | 0.11.1+wasi-snapshot-preview1 | Transitiva / Transitive | — | Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT | [Paquete oficial verificado / Verified official crate](https://static.crates.io/crates/wasi/wasi-0.11.1+wasi-snapshot-preview1.crate) · `LICENSE-APACHE`, `LICENSE-Apache-2.0_WITH_LLVM-exception`, `LICENSE-MIT` |
| `wasip2` | 1.0.4+wasi-0.2.12 | Transitiva / Transitive | — | Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT | [Paquete oficial verificado / Verified official crate](https://static.crates.io/crates/wasip2/wasip2-1.0.4+wasi-0.2.12.crate) · `LICENSE-APACHE`, `LICENSE-Apache-2.0_WITH_LLVM-exception`, `LICENSE-MIT` |
| `wit-bindgen` | 0.57.1 | Transitiva / Transitive | — | Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT | [Paquete oficial verificado / Verified official crate](https://static.crates.io/crates/wit-bindgen/wit-bindgen-0.57.1.crate) · `LICENSE-APACHE`, `LICENSE-Apache-2.0_WITH_LLVM-exception`, `LICENSE-MIT` |
| `x25519-dalek` | 2.0.1 | Transitiva / Transitive | sovereign | BSD-3-Clause | Cargo.toml local · LICENSE |
| `zerocopy` | 0.8.66 | Transitiva / Transitive | sovereign | BSD-2-Clause OR Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-BSD, LICENSE-MIT |
| `zerocopy-derive` | 0.8.66 | Transitiva / Transitive | — | BSD-2-Clause OR Apache-2.0 OR MIT | [Paquete oficial verificado / Verified official crate](https://static.crates.io/crates/zerocopy-derive/zerocopy-derive-0.8.66.crate) · `LICENSE-APACHE`, `LICENSE-BSD`, `LICENSE-MIT` |
| `zeroize` | 1.9.2 | Directa / Direct | runtime, sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `zeroize_derive` | 1.5.0 | Transitiva / Transitive | sovereign | Apache-2.0 OR MIT | Cargo.toml local · LICENSE-APACHE, LICENSE-MIT |
| `zmij` | 1.0.23 | Transitiva / Transitive | runtime, sovereign | MIT | Cargo.toml local · LICENSE-MIT |

## Python

Versiones y expresiones verificadas con `METADATA` en los dos entornos y con los archivos de licencia donde están disponibles. `pyhpke` requiere `cryptography>=42.0.1,<47`, de modo que la resolución M5 debe mantenerse separada de 51.0.1. `cryptography` carga CFFI en CPython, CFFI usa `pycparser`. Los extras como `bcrypt` (SSH), `click` (CLI de shamir-mnemonic) y herramientas de pruebas/docs no forman parte del objetivo local inspeccionado. En otros Python pueden activarse `typing-extensions` o `dataclasses` según versión y metadatos. / Metadata and available license files were examined in both environments. PyHPKE needs the separate M5 pin. Extras are outside the inspected runtime and conditional dependencies must be checked for other interpreter targets.

| Paquete / Package | Python base | Python M5 | SPDX | Uso / Scope |
| --- | --- | --- | --- | --- |
| `cffi` | 2.1.1 | 2.1.1 | MIT-0 | Transitiva fijada / Pinned transitive |
| `cryptography` | 51.0.1 | 46.0.7 | Apache-2.0 OR BSD-3-Clause | Directa / Direct |
| `pip` | 26.2.1 | 26.2.1 | MIT | Instalación / Installer |
| `pycparser` | 3.12 | 3.12 | BSD-3-Clause | Transitiva fijada / Pinned transitive |
| `pyhpke` | — | 0.6.4 | MIT | Directa / Direct |
| `shamir-mnemonic` | — | 0.3.0 | MIT | Directa / Direct |

El instalador `pip` incluye dependencias vendorizadas con sus propios avisos en su entorno excluido. Si se preparan binarios Python o un wheel propio, inspeccionar los componentes nativos de `cryptography` y CFFI (incluidos OpenSSL y libffi si efectivamente se redistribuyen) y obtener los avisos para esa build. El wheel de M5 incluye `_rust.abi3.so`. CPython y su biblioteca estándar se consideran entorno externo. / Exclude vendored pip and both environments. Inspect native payloads and preserved notices before bundling any wheels, including OpenSSL or libffi where present. CPython and its standard library are external runtime dependencies.

## JavaScript y herramientas / JavaScript and tooling

El lockfile de la web y el de la copia W2 coinciden. El CSS y las páginas estáticas generadas se sirven sin cargar markdown-it en el navegador; markdown-it se emplea en compilación. / Both website lockfiles match. markdown-it is used at build time. The static release does not load it in the browser.

| Paquete / Package | Versión / Version | SPDX | Uso / Scope |
| --- | --- | --- | --- |
| `argparse` | 3.0.4 | PSF-2.0 | Transitiva / Transitive |
| `entities` | 8.1.0 | BSD-2-Clause | Transitiva / Transitive |
| `linkify-it` | 6.1.2 | MIT | Transitiva / Transitive |
| `markdown-it` | 15.1.0 | MIT | Directa / Direct |
| `mdurl` | 2.1.0 | MIT | Transitiva / Transitive |
| `punycode.js` | 2.3.1 | MIT | Transitiva / Transitive |
| `uc.micro` | 3.0.0 | MIT | Transitiva / Transitive |

`playwright-core 1.66.0` (Apache-2.0) existe en `website/node_modules/`, fuera del lockfile web. El entorno M3 de QA fuera del árbol contiene `playwright 1.58.2`, `playwright-core 1.58.2` (Apache-2.0) y `fsevents 2.3.2` opcional (MIT). Chromium, Firefox y WebKit se usan como ejecutables de prueba externos con sus propios avisos. Node.js, npm, la toolchain Cargo/Rust y las herramientas nativas de Apple se usan externamente. La recuperación HTML incorpora JavaScript propio y la lista BIP39, con Web Crypto del navegador. Mantener fuera las cachés, los binarios, los entornos y las herramientas vendorizadas accidentalmente. / Playwright packages, browser builds, Node/npm, the Rust toolchain and Apple tools are external build/test dependencies. The standalone recovery bundle uses first-party JavaScript, the BIP39 wordlist and browser Web Crypto.

## Swift y macOS / Swift and macOS

No se halló manifiesto SwiftPM ni resolución de paquetes externa. El código local importa AppKit, CryptoKit, Darwin, Foundation, LocalAuthentication, Security, SwiftUI y UniformTypeIdentifiers. La integración usa un puente C y la biblioteca del motor Rust enlazada estáticamente en builds de macOS. El SDK, Swift, codesign y el sistema proporcionan capacidades propias; no se copian al árbol público. Cualquier runtime incorporado o framework embebido requiere revisar sus términos al inspeccionar la entrega final. / No SwiftPM manifest or resolved packages were found. SDK frameworks are system dependencies. Verify any embedded runtime or framework in the final build and resolve the GPL/Apple distribution questions in the [release review](PUBLICATION.md).

## Datos, vectores y gráficos / Data, vectors and graphics

- **BIP39.** `reference/python/english.txt` coincide con el SHA-256 documentado en el aviso original. `recovery.html` incorpora la lista y el permiso upstream. Conservar su copia textual y autores, aunque el crate Rust independiente `bip39` declare CC0. / The file matches the recorded SHA-256. Keep the upstream MIT attribution in the dictionary and offline HTML distribution. [BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki)
- **Vectores / Vectors.** G0.3 usa casos propios MIT para HKDF, HMAC y HPKE. Se conservan el crédito directo del corpus Ed25519 y el aviso MIT de Trezor para BIP39. / G0.3 uses original MIT cases for HKDF, HMAC and HPKE. The direct Ed25519 corpus credit and Trezor MIT notice for BIP39 remain. [Avisos ES](../es/THIRD_PARTY_NOTICES.md) · [Notices EN](../../THIRD_PARTY_NOTICES.md)
- **SLIP-0039.** El entorno local de `shamir-mnemonic` contiene sus datos y diccionario. Mantener el aviso upstream si se distribuye el paquete; el entorno completo se excluye. / Preserve upstream notices if the package or its wordlist is ever bundled. [Trezor](https://github.com/trezor/python-shamir-mnemonic)
- **Centauro, capturas y tipografía / Centaur, screenshots and fonts.** Regla de marca independiente. CSS utiliza tipografías de sistema y el wordmark web usa Georgia en composiciones gráficas. No se hallaron archivos de fuente vendorizados en las rutas fuente de la web. Véase la política de marca para el origen confirmado del centauro y el alcance de la selección de W2. / No font binaries were found in the website source paths. See the brand policy for confirmed centaur provenance and the scope of the W2 selection. [Política / Policy](../../TRADEMARKS.md)

Las condiciones abiertas descritas quedan en P-07. Esta revisión no equivale a autorización de redistribución ni a asesoramiento profesional. / The open items remain tracked under P-07. This review does not itself clear distribution.

## W4 · Dependencias del kit / Kit dependencies

Se incluyen `Cargo.toml`, `Cargo.lock` y requisitos Python fijados, sin cachés ni binarios de dependencias. Los compiladores, intérpretes y paquetes deben prepararse por separado. M3 y M5 conservan entornos Python distintos. No hay nuevas dependencias web. / Cargo manifest, lockfile and pinned Python requirements are included without caches or dependency binaries. Compilers, interpreters and dependencies require separate preparation. M3 and M5 retain separate Python environments. No web dependencies were added.
