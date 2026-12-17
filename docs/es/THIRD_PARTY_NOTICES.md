# Avisos de terceros

[English](../../THIRD_PARTY_NOTICES.md) · [Índice](README.md)

## Revisión L0 · 2026-12-15

El [informe de dependencias](../licensing/DEPENDENCIES.md) amplía este registro e identifica los avisos pendientes para cada plataforma. Los avisos y textos upstream de abajo se preservan. El JSON HPKE y los anclajes externos de pruebas siguen sujetos a las condiciones de sus fuentes. La política para material propio está en [Licencias](LICENSING.md).

## Diccionario inglés BIP39 incluido

`reference/python/english.txt` es una copia exacta del [diccionario oficial inglés](https://github.com/bitcoin/bips/blob/master/bip-0039/english.txt), obtenido el 2026-12-10. SHA-256: `2f5eed53a4727b4bf8880d8f3f199efc90e58503646d9ff8eff3a2ed3b24dbda`.

El [BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki) declara licencia MIT y atribuye autoría a Marek Palatinus, Pavol Rusnak, Aaron Voisine y Sean Bowe. La copia del diccionario no incluye otro aviso de copyright. Se conserva a continuación el texto de permiso MIT en inglés; este aviso no concede licencia al código propio de Autarké.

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

## Dependencias de M2

Metadatos inspeccionados localmente: bip39 2.2.0 (CC0-1.0); hkdf 0.12.4, hmac 0.12.1, sha2 0.10.9, serde 1.0.230 y serde_json 1.0.157 (MIT OR Apache-2.0); unicode-general-category 1.1.0 (Apache-2.0); cryptography 51.0.1 (Apache-2.0 OR BSD-3-Clause), cffi 2.1.1 (MIT-0), pycparser 3.12 (BSD-3-Clause). Cargo.lock y requirements.txt fijan las versiones utilizadas. Conservar licencias y avisos originales al redistribuir; esta lista no sustituye la revisión completa de dependencias transitivas o de Apple. P-07 sigue pendiente.

## Archivo M3

recovery.html incorpora el mismo diccionario inglés BIP39 con atribución y permiso MIT originales, para conservar el aviso al copiar el archivo. Las primitivas Web Crypto proceden del navegador; no se incluye dependencia criptográfica JavaScript. Playwright 1.58.2 y Firefox/WebKit descargados son herramientas de prueba solo de desarrollo en caché local, no recursos de ejecución. Instalarlos utilizó red; el HTML nunca los descarga. Licencia del código propio y aprobación de distribución pública siguen pendientes.

## Dependencias Rust M4

Metadatos Cargo inspeccionados localmente para AES-GCM, aleatoriedad del sistema, limpieza y serde derive, con transitivas en aarch64-apple-darwin. Cargo.lock fija versiones. Conservar licencias originales al redistribuir; esta lista no autoriza distribución. Sin paquetes Swift adicionales ni generador UniFFI.

| Paquete | Versión | Licencia declarada |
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

## Dependencias experimentales de M5

| Paquete | Versión | Licencia o licencias ofrecidas |
| --- | --- | --- |
| [hpke](https://crates.io/crates/hpke) | 0.13.0 | MIT OR Apache-2.0 |
| [ed25519-dalek](https://crates.io/crates/ed25519-dalek) | 2.2.0 | BSD-3-Clause |
| [gf256](https://crates.io/crates/gf256) | 0.3.1 | BSD-3-Clause |
| rand / rand_chacha | 0.8.5 / 0.9.0 | MIT OR Apache-2.0 |
| [PyHPKE](https://pypi.org/project/pyhpke/) | 0.6.4 | MIT |
| [cryptography](https://pypi.org/project/cryptography/) | 46.0.7 (entorno M5) | Apache-2.0 OR BSD-3-Clause |
| [shamir-mnemonic](https://pypi.org/project/shamir-mnemonic/) | 0.3.0 | MIT |

Consulta el fichero de bloqueo de Cargo y los requisitos Python de M5 para la resolución. La referencia usa un símbolo privado de interpolación de la biblioteca de Trezor fijada. Verifica ese símbolo y el vector cruzado antes de actualizar. El vector HPKE oficial procede del [corpus de vectores HPKE de CFRG](https://github.com/cfrg/draft-irtf-cfrg-hpke/blob/master/test-vectors.json).

## L0.1 · Procedencia y redistribución de HPKE

El JSON local coincide con un registro del [corpus del CFRG fijado por RFC 9180](https://github.com/cfrg/draft-irtf-cfrg-hpke/blob/5f503c564da00b0687b3de75f1dfbdfc4079ad31/test-vectors.json), de la suite Base / X25519 / HKDF-SHA256 / ChaCha20Poly1305. Coinciden todos los valores seleccionados, incluido el registro de cifrado 0. Autarké seleccionó campos y convirtió el array en un objeto único `encryption`. La [política upstream de contribución](https://github.com/cfrg/draft-irtf-cfrg-hpke/blob/5f503c564da00b0687b3de75f1dfbdfc4079ad31/CONTRIBUTING.md) remite a BCP 78/79 y a las disposiciones del Trust.

Las [secciones 3.c.iii y 8.c del TLP](https://trustee.ietf.org/documents/trust-legal-provisions/tlp-5/) permiten los extractos sin modificar y con atribución, con los avisos originales cuando corresponda. El RFC pertenece al flujo IRTF, para el que §8.g excluye expresamente la concesión sobre componentes de código de §4. El permiso para redistribuir este JSON transformado sigue sin confirmarse. Queda fuera de la exportación de código fuente hasta obtener un permiso explícito o sustituirlo por un vector cuya redistribución esté autorizada. Cualquier sustitución requiere actualizar las pruebas Rust y Python que lo usan.

El [inventario de dependencias](../licensing/DEPENDENCIES.md) registra los paquetes oficiales verificados y las ubicaciones de los avisos upstream para las siete dependencias adicionales de Rust.

## L0.2 · Vectores HPKE propios

El extracto del CFRG descrito arriba se conserva como vector histórico local. Las dos suites de prueba y el inventario de publicación ya no lo incluyen. Se conserva el crédito de origen. El [JSON sustituto](../../tests/vectors/hpke-autarke-base-x25519-chacha.json) y su [generador](../../tests/build_hpke_vectors.py) son material original de Autarké Project bajo MIT, Copyright (c) 2026 Alex Lara. Usan la suite en modo Base (0, 32, 1, 3) definida en RFC 9180. El generador deriva los IKM del destinatario y del emisor efímero aplicando SHA-256 a las etiquetas ASCII literales del vector. Usa exclusivamente información de contexto, AAD y texto en claro ficticios, incluido un caso separado con entradas de mensaje vacías. El JSON recoge ambos IKM, las claves públicas, el encapsulado y las entradas y el texto cifrado para la secuencia cero. PyHPKE 0.6.4 reproduce y abre el texto cifrado. Rust hpke 0.13.0 comprueba ambas claves públicas y abre el mismo texto cifrado de forma independiente. Los casos se generaron sin reutilizar valores del vector CFRG. [RFC 9180](https://www.rfc-editor.org/rfc/rfc9180.html)

## G0.2–G0.3 · Vectores de conformidad de terceros

Los valores incrustados son datos de prueba. Los archivos Rust y Python implementan las pruebas localmente. Los avisos de los RFC rigen los materiales a los que se refieren. La revisión de datos no extiende las licencias generales de Autarké a material de terceros. [IETF IPMC FAQ](https://www.ietf-ipm.org/faq/) · [TLP archive](https://trustee.ietf.org/documents/trust-legal-provisions/)

| Caso y uso en Autarké | Fuente, términos y decisión |
| --- | --- |
| Ed25519, mensaje vacío, en [`core/src/sovereign.rs`](../../core/src/sovereign.rs) y [`tests/test_sovereign.py`](../../tests/test_sovereign.py) | Los nombres de las pruebas identifican RFC 8032 §7.1 TEST 1, enero de 2017, Simon Josefsson e Ilari Liusvaara. La semilla y firma coinciden con la primera entrada del corpus de julio de 2011 de Bernstein, Duif, Lange, Schwabe y Yang. El sitio original incluye `sign.input` entre los cuatro archivos de la implementación Python cuya distribución describe como dominio público. Se acredita esa fuente directa para los dos valores, y el RFC para la identificación del caso. Se propone conservarlos con este crédito. La declaración del corpus no se extiende al texto del RFC. [RFC 8032](https://www.rfc-editor.org/rfc/rfc8032.html#section-7.1) · [Software y declaración original](https://ed25519.cr.yp.to/software.html) · [Corpus](https://ed25519.cr.yp.to/python/sign.input) |
| BIP39, entropías de 256 bits y mnemónicos, en [`core/src/lib.rs`](../../core/src/lib.rs) y [`tests/test_reference.py`](../../tests/test_reference.py) | Entradas inglesas 9 y 12 de Trezor python-mnemonic, revisión `b57a5ad77a981e743f4167ab2f7927a55c1e82a8` del 27 de agosto de 2024. Coinciden los pares de entropía y mnemónico. La revisión incluye una licencia MIT de Pavol Rusnak. Se conservan con el aviso original reproducido abajo. El aviso del diccionario BIP39 se conserva por separado. [vectors.json](https://github.com/trezor/python-mnemonic/blob/b57a5ad77a981e743f4167ab2f7927a55c1e82a8/vectors.json) · [LICENSE](https://github.com/trezor/python-mnemonic/blob/b57a5ad77a981e743f4167ab2f7927a55c1e82a8/LICENSE) |
| HPKE, RFC 9180 | Se conservan los dos casos propios de L0.2 y las pruebas cruzadas. El extracto externo histórico sigue fuera del inventario. |

### Aviso MIT original de Trezor python-mnemonic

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

## G0.3 · Casos propios HKDF-SHA-256 y HMAC-SHA-256

[`hkdf-hmac-autarke.json`](../../tests/vectors/hkdf-hmac-autarke.json) contiene cuatro casos propios de Autarké Project bajo MIT, Copyright (c) 2026 Alex Lara. Las entradas son etiquetas ASCII públicas y ficticias codificadas en hexadecimal. HKDF verifica PRK y OKM de 42 y 64 bytes, con contexto no vacío y vacío, respectivamente. HMAC verifica un mensaje no vacío con una clave corta y un mensaje vacío con una clave superior al bloque SHA-256. Los resultados no se calculan durante las pruebas para formar sus expectativas.

Se congelaron el PRK y los tags calculados con `openssl mac` y los OKM calculados con `openssl kdf` (OpenSSL 3.6.4). Apple CryptoKit reprodujo los cuatro casos con `HMAC<SHA256>` y `HKDF<SHA256>`. Rust y Python comparan sus resultados con el mismo JSON. Los RFC se citan como especificaciones técnicas. Los casos publicados anteriormente por el IETF fueron sustituidos en todo el historial destinado a publicación. [RFC 5869](https://www.rfc-editor.org/rfc/rfc5869.html) · [RFC 4231](https://www.rfc-editor.org/rfc/rfc4231.html)

## W2.1 · Biblioteca de soberanía digital

La biblioteca contiene texto original CC BY-SA 4.0 y enlaces a fuentes técnicas sujetas a sus respectivos términos. La edición sin conexión no incorpora las publicaciones enlazadas. Las referencias constan en el [inventario de fuentes](../../website/sovereignty/es/sources.md). Markdown-it 15.1.0 sigue siendo una dependencia de compilación fijada en el lockfile existente, con el HTML de entrada desactivado. W2.1 no añade dependencias. Se mantiene la política de marca para los recursos del centauro.

## W3 · Knowledge Kit

Cada kit incluye la herramienta de recuperación autónoma original, fuentes independientes CLI/Python y vectores públicos. Conserva el aviso MIT y los avisos originales de terceros junto a las herramientas y al diccionario BIP39. El kit enumera requisitos Python y no incorpora intérprete ni binarios de dependencias ajenas. Knowledge y Virgil originales emplean CC BY-SA 4.0. El generador estático mantiene Markdown-it fijado y limitado a compilación.

## W4 · Protocol Kit

El kit de preservación incorpora el manifiesto Cargo con su lockfile, requisitos Python, fuentes de recuperación, vectores propios y el diccionario inglés BIP39 con atribución. No redistribuye binarios de dependencias ni compiladores. Se conservan las licencias de documentación, código MIT y fuentes de app GPL-3.0-only. El vector HPKE externo anterior y los casos HKDF/HMAC sustituidos permanecen fuera.
