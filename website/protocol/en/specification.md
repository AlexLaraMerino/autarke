# Identity and v1 derivation

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Normative P-01–P-04 contract reproduced below.** M4 enrollment draws entropy from the OS CSPRNG; the English wordlist is pinned and redistributed with its notice. The checksum detects mistakes and establishes neither secrecy nor identity. Keep Bitcoin phrases separate. Sync and Discovery identifiers do not establish M6 capabilities. See [formats](formats.md) for implemented M5 Ed25519/X25519 conversion; the pending-conversion note in P-01 reflects historical M1 scope.

## Equivalent pseudocode {#pseudocode}

Validate domain, username, revision, profile and phrase using P-01–P-04. Each `next_byte` call preserves the stream position. Exhaustion fails without returning a partial result.

```text
entropy = decode_bip39_english_24_and_check_sha256(mnemonic)
key = HKDF_SHA256(entropy, ASCII("autarke/v1/root"), ASCII("autarke/v1/password"), 32)
prefix = LP(ASCII("autarke/v1/credential")) || LP(UTF8(domain_v1))
         || LP(UTF8(username)) || u32be(revision) || LP(ASCII(profile_id))
stream = HMAC_SHA256(key, prefix || u32be(c)) for c = 0 .. 4294967295
repeat:
    candidate = ""
    while length(candidate) < profile.length:
        b = next_byte(stream)             # stop on exhaustion, never wrap
        if b < profile.threshold:
            candidate += profile.alphabet[b mod length(profile.alphabet)]
    if profile.composition(candidate): return candidate
```

## domain-v1 examples {#examples}

| Input | `strip_www` | Result |
| --- | --- | --- |
| `HTTPS://WWW.Example.TEST.:00443/path?x=1#f` | false | `www.example.test:443` |
| `HTTPS://WWW.Example.TEST.:00443/path?x=1#f` | true | `example.test:443` |
| `xn--bcher-kva.example:65535` | false | `xn--bcher-kva.example:65535` |
| `www.www.example.test` | true | `www.example.test` |
| `a..b`, `127.0.0.1`, `http://[::1]`, `ftp://a` | false | `invalid_domain` |
| `é.test`, `a.test/ré`, `example.test:65536` | false | `invalid_domain` |

Public fixture `root-0-standard-v1` contains PRK, every sector, serialization, blocks and output in its first entry. Use those exact values rather than copying intermediate results into a second maintained document. Effective username and revision form part of derivation; title, notes and descriptive URL do not. An absent port and explicit port are distinct identities.
