# BTC.2 · Donaciones Bitcoin firmadas / Signed Bitcoin donations

Revisión exclusivamente local. La página toma las dos direcciones de `donations.txt` y ofrece el documento, firma, clave pública y huella. / Local review. Both displayed addresses come from the signed text. The four original public files are available for download.

Se verificó la firma separada con GnuPG en un llavero temporal inicializado vacío. Una primaria Ed25519 de certificación con huella `3082240F06C561B762B27132396D8E902D51A23A`, caducidad 2031-12-15, y una subclave Ed25519 de firma con huella `30E9DEC6F2D4BBA0EFA22334CB0474A170BDBEB8`, caducidad 2027-12-16. GnuPG devolvió VALIDSIG de la subclave y confianza sin establecer. / A fresh temporary OpenPGP home verified the detached signature, both fingerprints and expirations. Trust remained undefined.

Pendientes / Pending: recepción y gasto en ambas modalidades, segunda copia física de OpenPGP, retirada de la primaria que permanece temporalmente en el Mac, y difusión de la huella mediante un canal independiente. / Receive and spend tests for both methods, second physical OpenPGP backup, removal of the primary key temporarily on the owner's Mac, and fingerprint distribution through an independent channel.

QR locales / Local QR: `qrcode` 8.2 (BSD-3-Clause), Pillow 13.0.0 (MIT-CMU), verificación con ZXing-C++ 3.2.2 (Apache-2.0) en entorno auxiliar. Ninguna dependencia nueva en el build web. / Auxiliary tools only, with no new website build dependency. Decoding checks are separate from wallet compatibility. [BIP-352](https://bips.dev/352/) · [BIP-350](https://bips.dev/350/)

QA.3 mantiene su dictamen y su revisión independiente pendiente. Antes de G1, usar el inventario actualizado y repetir la comprobación del árbol candidato. / QA.3 retains its verdict and independent-review gate. Use the updated allowlist and recheck the proposed tree before G1.
