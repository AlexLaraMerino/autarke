# Identidad y derivación v1

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Contrato normativo P-01–P-04 reproducido abajo.** El software de enrolamiento M4 obtiene azar del CSPRNG del OS; el diccionario inglés está fijado y se redistribuye con su aviso. El checksum detecta errores, no secreto ni identidad. No reutilices frases de Bitcoin. Los identificadores Sync y Discovery no implican capacidades M6. Para conversiones Ed25519/X25519 efectivamente implementadas en M5 consulta [formatos](formats.md); la nota de P-01 sobre conversiones pendientes pertenece al alcance histórico de M1.

## Pseudocódigo equivalente {#pseudocode}

Valida dominio, usuario, revisión, perfil y frase según P-01–P-04. Cada llamada a `next_byte` conserva la posición del flujo. Si se agota, falla sin devolver resultado parcial.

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

## Ejemplos domain-v1 {#examples}

| Entrada | `strip_www` | Resultado |
| --- | --- | --- |
| `HTTPS://WWW.Example.TEST.:00443/path?x=1#f` | false | `www.example.test:443` |
| `HTTPS://WWW.Example.TEST.:00443/path?x=1#f` | true | `example.test:443` |
| `xn--bcher-kva.example:65535` | false | `xn--bcher-kva.example:65535` |
| `www.www.example.test` | true | `www.example.test` |
| `a..b`, `127.0.0.1`, `http://[::1]`, `ftp://a` | false | `invalid_domain` |
| `é.test`, `a.test/ré`, `example.test:65536` | false | `invalid_domain` |

En el vector público `root-0-standard-v1`, la primera entrada contiene valores para PRK, cada sector, serialización, bloques y salida. Usa esos valores exactos en vez de copiar resultados intermedios a documentación duplicada. El usuario y revisión efectivos forman parte del contrato; título, notas y URL descriptiva no. La ausencia de puerto y un puerto explícito son identidades distintas.
