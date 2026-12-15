# Pairing and mutual authentication v1

[Español](docs/es/PAIRING_PROTOCOL.md) · [Common encoding](NETWORK_PROTOCOL.md)

Pairing grants local consent to a communications peer. Both devices must already know the same pinned manifest and active authority head and already be certified there. If membership or the head is missing, verify an authority bootstrap file and complete sovereign enrollment independently. Pairing never authorizes or sends the seed, private keys or permanent operational keys.

## TLS pinning

TLS leaf is a single self-signed X.509 v3 Ed25519 certificate carrying the installation signing public key in RFC 8410 SPKI. Issuer and subject are the same one-CN name, CN lowercase full hex installation ID. Positive minimally encoded nonzero serial from 1..2^159−1; validity UTC 2020-01-01 00:00:00Z to 2099-12-31 23:59:59Z (RFC 5280 UTC/GeneralizedTime choice); no extensions or unique IDs. Ed25519 algorithm OID 1.3.101.112 with absent parameters for all occurrences. Accept DER only. Check both X.509 self-signature and TLS CertificateVerify and Finished, validity on local clock (bad clock fails; correct it offline), role, ALPN and unique SPKI match to the currently active sovereign-signed certificate with permission 0. Verify the pinned manifest and current head independently before this lookup. On the scanning client require the QR inviter certificate ID; on ordinary sessions both sides require the locally approved peer. A TLS leaf is a delivery wrapper, with authority granted by the pinned roster rather than an arbitrary CA/hostname. No public trust store, DNS lookup, SNI, certificate override, OCSP or AIA downloads. Use full mutual TLS, protected key signing, and abort on unsupported provider capabilities. Do not send application bytes or accept early data before TLS authenticates. [RFC 8410](https://www.rfc-editor.org/rfc/rfc8410.html) · [RFC 5280](https://www.rfc-editor.org/rfc/rfc5280.html)

## QR and exact handshake messages

QR byte mode contains `C([1,0,qid:b16,token:b24,inviter_cert:b32,head:b32,120,locator])`. qid and token independently random; inviter stores them only in memory. Locator `[0,ip:b4|b16,port:u16]` with port 1..65535 and scope selected locally for IPv6; or `[1,instance:b16]` for a temporary Bonjour instance under the service in discovery. mDNS instance label is lowercase hex of b16. Maximum QR payload 256 bytes. Fixed lifetime 120 seconds measured by inviter monotonic elapsed time (and client from scan for its own attempt); suspend, lock, network change or cancellation invalidates it. No timestamp from QR controls expiration. No private material in QR except the ephemeral bearer token, whose disclosure still requires valid membership and human comparison.

Use framed messages per [SYNC_PACKAGE_FORMAT](SYNC_PACKAGE_FORMAT.md), pairing kinds 1–3 and QR confirmation kind 4, before sync frames. Role 0 inviter/TLS server, 1 scanner/client. In a normal paired connection use `qid=null`, `token=null` and the same challenge exchange with no QR; phase type/role are exact. Send scanner first then inviter in each round.

1. `Hello=[1,role,mid,head,cert_id,n:b32,qid:b16|null,token:b24|null]` with fresh OS random nonce. Role 1 supplies token only for QR; role 0 always sends null. Verify TLS identity equals cert ID, exact current head and manifest, token, ticket age and both roles. Atomically claim ticket on first authenticated matching Hello, restrictive single claim; consume it even if later canceled. No retries on a claimed ticket.
2. `T=H(D("pair-transcript")||C([Hello_0,Hello_1]))`. `E=TLS-Exporter("EXPORTER-Autarke-M6-v1",T,32)` from the full handshake. Each role r generates fresh challenge b32 and sends `[1,r,enc:b32,ct:b48]` using HPKE to the other certified transport key, `info=D("pair-proof")||C([T,E,r])`, `AAD=C([1,r,cert_0,cert_1])`. Plaintext is the challenge bytes. Then each sends `[1,r,proof:b32]` where proof is `H(D("pair-answer")||C([T,E,r,peer_challenge]))`. Compare in constant time and abort on any mismatch. No direct application access before both pass.
3. For QR, both display the first 20 bits (first five uppercase hex characters) of `H(D("pair-sas")||C([T,E,challenge_0,challenge_1]))`. Both owners compare locally or over an independent channel and confirm. Each sends kind 4 `[1,role,true,H(D("pair-confirm")||C([T,E]))]` inside TLS after confirmation. Persist only the peer certificate ID under the pinned manifest; two confirmations gate local persistence/sync release. Paired connection checks consent on both sides and omits the SAS/confirm round. A crash may persist consent on only one side; the next connection fails closed until both approve again. Remove consent on revocation/rekey of the device certificate.

Limit one active invite and one in-progress pairing per installation, four authenticated Hello attempts per minute, four concurrent TLS handshakes total and ten seconds per handshake. Changed QR bytes, copied old Hello or wrong SAS never silently confirm. Optical relay by an authorized compromised peer or coerced comparison remains possible. QR variants: three random purely aesthetic local pixel-art versions of the official centaur, never encode meaning; preserve quiet zone, contrast and finder/alignment patterns; offer ordinary QR. Web handles official art, M6.4 integrates/scans on real devices.

```mermaid
sequenceDiagram
  participant A as Inviter
  participant B as Scanner
  A-->>B: One-use QR, 120 s
  B->>A: Start full TLS 1.3, both roster pins
  B->>A: Hello, exporter and mutual HPKE challenges
  A->>B: Compare SAS and exchange confirmed consent
  B->>A: Bounded authorized sync
```
