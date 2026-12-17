# Verifying software

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

Separate two questions: does the file match what was released, and did the release come from the expected source? A SHA-256 hash compares bytes. A signed manifest binds hashes to a key you have to authenticate.

## Learning objectives {#objectives}

Calculate a local hash and distinguish it from verifying a signature using an authenticated key.

## How it works {#concepts}

Use harmless local file `abc.txt` containing exactly the three ASCII bytes `abc`. On macOS use `shasum -a 256 abc.txt`; on Linux with GNU Coreutils use `sha256sum abc.txt`; in PowerShell use `Get-FileHash -Algorithm SHA256 -LiteralPath .\abc.txt`. The exercise gives the expected 64 digits. For real software, follow the current official guide, check the signing-key fingerprint through an independent official channel and verify the manifest signature before comparing the image hash. If the vendor uses a different trust chain, such as a signed installer, follow that procedure.

### Checking a signed manifest {#signed-manifest}

With GnuPG installed and the manifest and signature in the same folder, the review example uses fictional files `SHA256SUMS`, `SHA256SUMS.sig` and `demo.pub.asc`. The sequence is the same on macOS and Linux when GnuPG is installed. Compare the fingerprint with one published through an official source you can already authenticate. Check expected filenames, accepted key and rotation guidance in the vendor documentation. Some Debian images use SHA-512 instead of SHA-256.

```sh
gpg --show-keys --with-fingerprint demo.pub.asc
# Compare the full fingerprint through an official channel before importing.
gpg --import demo.pub.asc
gpg --verify SHA256SUMS.sig SHA256SUMS
# macOS: shasum -a 256 -c SHA256SUMS
# Linux with GNU Coreutils:
sha256sum -c SHA256SUMS
```

Check that the valid signature comes from the expected fingerprint and that the verified hash goes with the exact file you will use. Stop installation on errors, unexpected keys, invalid signatures or expiry with no official explanation. A lab file with its own key can rehearse the process, but cannot verify a real vendor's provenance.

## Practical exercise {#exercise}

Create `abc.txt` with `printf %s abc > abc.txt` in a practice directory with no prior file. The expected hash is `ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad`. Add a character to a copy and hash it again. With a real ISO, proceed only when key, signature and hash agree. The PowerShell example reads the test file prepared with those same bytes.

## Risks, limits and common mistakes {#limits}

An attacker replacing both download and hash list can keep them consistent. A valid signature from an unknown key likewise establishes no provenance. A reproducible build allows artifact comparisons; dependencies, tools and source still require review.

## Frequently asked question {#faq}

**Does a checksum help without a signature?** It detects changes relative to that value. Authenticity depends on how you obtained the value and trust in its source.

## References {#references}

- [Debian · Installation media verification](https://www.debian.org/CD/verify)
- [Canonical · Ubuntu image verification](https://documentation.ubuntu.com/security/software-integrity/image-verification/)
- [NIST FIPS 180-4 · Secure Hash Standard](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.180-4.pdf)
- [Microsoft Learn · Get-FileHash](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/get-filehash)
- [GNU · sha2 utilities](https://www.gnu.org/software/coreutils/manual/html_node/sha2-utilities.html)
- [Reproducible Builds · Definition](https://reproducible-builds.org/docs/definition/)

## Related chapters {#related}

- [Preparation and installation](c04-installation.md)
- [Open formats and reproducibility](a05-formats.md)
- [Bilingual glossary](glossary.md)
