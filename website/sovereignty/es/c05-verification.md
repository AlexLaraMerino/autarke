# Verificación de software

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Revisión** 2026-12-15 · **Versión** 1.1 · CC BY-SA 4.0 · **Nivel** Intermedio

Separa dos preguntas: si el archivo coincide con el publicado y si la publicación viene del origen esperado. Un hash SHA-256 compara bytes. Una firma del manifiesto relaciona sus hashes con una clave que debes autenticar.

## Objetivos de aprendizaje {#objectives}

Calcula un hash local y distingue el resultado de verificar una firma con una clave auténtica.

## Cómo funciona {#concepts}

Ejemplo inocuo con el archivo local `abc.txt` que contiene exactamente los tres bytes ASCII de `abc`. En macOS usa `shasum -a 256 abc.txt`; en Linux con GNU Coreutils, `sha256sum abc.txt`; en PowerShell, `Get-FileHash -Algorithm SHA256 -LiteralPath .\abc.txt`. Los 64 dígitos esperados están en la práctica. Para software real, sigue la guía oficial de tu versión, comprueba la huella de la clave por un canal oficial independiente y verifica la firma del manifiesto antes de comparar el hash de la imagen. Si el proveedor usa una cadena de confianza distinta, como firma del instalador, sigue su procedimiento.

### Comprobar un manifiesto firmado {#signed-manifest}

Con GnuPG instalado y el manifiesto y su firma en la misma carpeta, el ejemplo de revisión usa los archivos ficticios `SHA256SUMS`, `SHA256SUMS.sig` y `demo.pub.asc`. En macOS y Linux la secuencia es la misma si dispones de GnuPG. Una huella coincide solo si la comparas con la publicada por una fuente oficial que ya puedes autenticar. Consulta el nombre real de los archivos, la clave aceptada y su política de renovación en la guía del proveedor. Algunas imágenes de Debian usan SHA-512 en lugar de SHA-256.

```sh
gpg --show-keys --with-fingerprint demo.pub.asc
# Compara la huella completa por un canal oficial antes de importar.
gpg --import demo.pub.asc
gpg --verify SHA256SUMS.sig SHA256SUMS
# macOS: shasum -a 256 -c SHA256SUMS
# Linux con GNU Coreutils:
sha256sum -c SHA256SUMS
```

Comprueba que la firma válida corresponde a la huella esperada y que el hash verificado corresponde exactamente al archivo que vas a utilizar. Ante error, clave distinta, firma no válida o vencimiento sin explicación oficial, detén la instalación. Una copia de laboratorio con su propia clave sirve para ensayar el proceso, no para verificar la procedencia de un proveedor real.

## Ejercicio práctico {#exercise}

Crea `abc.txt` con `printf %s abc > abc.txt` en una carpeta de prueba sin un archivo previo. El hash esperado es `ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad`. Añade un carácter en una copia y vuelve a calcular. Para una ISO real solo continuarías si la clave, la firma y el hash coinciden. El ejemplo de PowerShell lee el archivo de prueba preparado con esos mismos bytes.

## Riesgos, límites y errores frecuentes {#limits}

Un atacante que cambia descarga y lista de hashes hace que ambos cuadren. Una firma válida con una clave desconocida tampoco establece origen. Una compilación reproducible permite contrastar artefactos, pero las dependencias, herramientas y fuentes siguen requiriendo revisión.

## Pregunta frecuente {#faq}

**¿Un checksum sirve si falta la firma?** Sirve para detectar cambios respecto a ese valor. La autenticidad depende de cómo obtuviste el valor y de la confianza en su origen.

## Referencias {#references}

- [Debian · Installation media verification](https://www.debian.org/CD/verify)
- [Canonical · Ubuntu image verification](https://documentation.ubuntu.com/security/software-integrity/image-verification/)
- [NIST FIPS 180-4 · Secure Hash Standard](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.180-4.pdf)
- [Microsoft Learn · Get-FileHash](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/get-filehash)
- [GNU · sha2 utilities](https://www.gnu.org/software/coreutils/manual/html_node/sha2-utilities.html)
- [Reproducible Builds · Definition](https://reproducible-builds.org/docs/definition/)

## Capítulos relacionados {#related}

- [Preparación e instalación](c04-installation.md)
- [Formatos abiertos y reproducibilidad](a05-formats.md)
- [Glosario bilingüe](glossary.md)
