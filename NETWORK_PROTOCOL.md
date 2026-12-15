# Autarké Network v1 · M6.1 review draft

[Español](docs/es/NETWORK_PROTOCOL.md) · [Decision register](DECISIONS.md) · 2026-12-15

M5 was accepted experimentally on 2026-12-15. M6.1 specifies a candidate protocol for owner review. Every installation can operate independently offline. The network carries approved credential changes within one sovereign identity. It has no master, accounts, central server, mandatory Internet, telemetry or external identity/discovery provider. The 24 words stay at the installation where the owner enters them. Password derivation v1, M5 Ledger and M5 backup bytes remain compatible.

## Documents and authority

| Area | Normative proposal |
| --- | --- |
| Identity, permissions, membership and forks | [DEVICE_AUTHORITY](DEVICE_AUTHORITY.md) |
| Initial pairing and subsequent mutual authentication | [PAIRING_PROTOCOL](PAIRING_PROTOCOL.md) |
| Rotating local advertisements | [DISCOVERY_PROTOCOL](DISCOVERY_PROTOCOL.md) |
| Event framing, storage and snapshots | [SYNC_EVENT_FORMAT](SYNC_EVENT_FORMAT.md) |
| Concurrent edits and explicit resolution | [SYNC_CONFLICTS](SYNC_CONFLICTS.md) |
| Epoch keys, distribution and recovery | [EPOCH_PROTOCOL](EPOCH_PROTOCOL.md) |
| Manual files and link messages | [SYNC_PACKAGE_FORMAT](SYNC_PACKAGE_FORMAT.md) |
| Security scope and release gates | [NETWORK_THREAT_MODEL](NETWORK_THREAT_MODEL.md), [NETWORK_TEST_PLAN](NETWORK_TEST_PLAN.md) |

## Common encoding and cryptography

All structures in these documents are exact ordered CBOR arrays. `C(x)` is RFC 8949 §4.2.1 core deterministic CBOR with shortest integer and length encodings; strings and arrays have definite lengths. Allow only nonnegative integers (explicit widths are maximum bit widths, not fixed wire widths), byte strings `bN` of exactly N bytes, valid UTF-8 text `t`, arrays, Booleans and literal null. Reject maps, tags, floats, negative numbers, invalid UTF-8, unknown types/versions/reserved values, wrong arity, trailing bytes and noncanonical encodings. Validate signed/ciphertext input before use. Lists designated sets are strictly increasing by unsigned bytewise lexicographic order of the indicated key. Preserve text octets, specifically the exact v1 username. Wire limits use binary KiB/MiB. `H(x)` is SHA-256. `Z` is 32 zero bytes and is never a real ID. `D(x)` is exact ASCII `autarke/m6/` + label `x` + NUL. Concatenation is denoted by `||`.

Signed object `S(k,B) = C([1,k,C(B),sig])` where `C(B)` is a byte string and `sig=Ed25519.Sign(sk,D("signed")||C([1,k,C(B)]))`. The ID is `H(S)` over the complete canonical bytes. Kind registry: 1 device certificate, 2 authority state, 3 operational event, 4 epoch wrap, 5 recovery companion, 6 manual package. Reject invalid or noncanonical Ed25519 keys/signatures and invalid X25519 encodings/low-order inputs with vetted libraries. Verify role-specific authority, device and recipient binding in addition to signatures. An object version, frame version or ALPN mismatch terminates the exchange. No downgrade negotiation.

Use TLS 1.3, ALPN ASCII `autarke-m6/1`, full mutually authenticated handshakes only; turn off early data, PSKs and resumption. Use HPKE Base suite 0x0020/0x0001/0x0003 and fresh encapsulation per envelope; each recipient is distinct. HPKE does not authenticate the sender. Signed wrappers or the authenticated channel provide sender authentication as specified. Event/snapshot encryption uses ChaCha20-Poly1305 and HKDF-SHA256 with separate contexts. No new primitives. [TLS 1.3 (RFC 9846)](https://www.rfc-editor.org/rfc/rfc9846.html) · [TLS channel binding](https://www.rfc-editor.org/rfc/rfc9266.html) · [CBOR](https://www.rfc-editor.org/rfc/rfc8949.html) · [HPKE](https://www.rfc-editor.org/rfc/rfc9180.html) · [Ed25519](https://www.rfc-editor.org/rfc/rfc8032.html)

## Transport and routing

| Platform | Direct Apple Wi-Fi | Local TCP (Wi-Fi / Ethernet) | Manual files |
| --- | --- | --- | --- |
| macOS, primary | Candidate: Network.framework `NWConnection/NWListener/NWBrowser`; require real-device path and capture evidence before claiming direct | Candidate: same APIs or bound sockets; sandbox client/server only in future Network target | Candidate: OS file picker, independent of permissions for network; AirDrop is external optional transfer |
| iOS/iPadOS, future | Candidate; foreground pairing, background/permissions device-tested | Candidate; Local Network privacy and OS background rules apply | Candidate; OS picker / optional AirDrop |
| Linux/Windows, future | Apple transport unavailable | Candidate; explicit interface binding, firewall and path checks per OS | Candidate; interoperable bytes, no platform-specific container |
| Android, future | Apple transport unavailable; BLE deferred everywhere | Candidate; verify OS local-network permission, sockets and lifecycle before enabling | Candidate; verify file access, key custody and limits |

`includePeerToPeer` admits P2P candidates. It does not prove the actual path is direct. Apple documents interface requirements/prohibitions and notes that the newer peer-to-peer builder option does not take effect when a specific interface is required. Do not equate Wi-Fi, an interface name, or a framework privacy class with a proof of routing. Validate selected interface, endpoint, route and interface changes on real supported systems. If direct/on-link status cannot be established, close the attempt. Portable LAN can be chosen explicitly and separately. Apple Local Network privacy applies to Bonjour and direct local traffic; review platform/version differences (macOS 15+, iOS/iPadOS 14+), `NSLocalNetworkUsageDescription`, `NSBonjourServices`, and signed macOS sandbox client/server grants for Network only. Test denial and background operation, with no silent permission broadening. [Apple TN3151](https://developer.apple.com/documentation/technotes/tn3151-choosing-the-right-networking-api) · [NWParameters](https://developer.apple.com/documentation/network/nwparameters) · [P2P builder](https://developer.apple.com/documentation/network/nwparametersprovider/peertopeerincluded%28_%3A%29) · [Apple TN3179](https://developer.apple.com/documentation/technotes/tn3179-understanding-local-network-privacy)

For TCP bind the actual approved Wi-Fi/Ethernet or OS-verified peer-to-peer interface. Require an on-link route with no gateway; allow IPv4 RFC1918 on-link and IPv6 link-local with locally supplied interface scope only. Reject public, loopback, unspecified, broadcast, multicast and IPv4-mapped IPv6 TCP endpoints; mDNS is the sole discovery multicast exception. For mDNS require approved link only, standard link-local groups and hop checks, refuse unicast DNS fallback. Use literal endpoints after validated local resolution. Reject VPN, tunnel, virtual or cellular paths, proxy/relay and redirects; fail closed if the platform cannot enforce the boundary, and close on interface, route, address or authorization change. Fallback is explicit manual file exchange. AirDrop may be chosen by the user outside the app networking path. Do not infer exclusively offline transfer from its use. No STUN/TURN, UPnP, public DNS or fallback endpoints, external updates as dependency, or outbound telemetry.

## Component and mode boundary

`OS permission + on-link transport → mutual TLS → authenticated bounded frames → verify authority/key/object → transactional local materialization`. Files enter at the authenticated object stage after package verification. The existing offline build retains M0–M5, without network entitlements; network settings are a different boundary from OS-enforced isolation. In Network, **automatic** runs only unlocked, authorized and OS-permitted, and on recognized paired peers; **manual** starts one explicit local session or imports/exports an encrypted package; **isolated** stops discovery/connections, clears transient session state and starts no sockets. Relock, sleep, route changes and authority transition close old sessions; generation checks discard late results. No daemon or privileged helper is proposed. Offline has no network code path; a later offline build may inspect encrypted files only if an explicit review permits it without changing M0–M5 guarantees.

### OS and mode permissions

| Target or mode | Connections and discovery | User consent and custody |
| --- | --- | --- |
| macOS Offline | No sandbox grants for network client/server, no network subsystem | Existing M0–M5, current Data Protection Keychain and user-selected files |
| Future macOS Network, automatic or manual live | Proposed `com.apple.security.network.client` and `com.apple.security.network.server`; Local Network OS grant where applicable, Bonjour declarations if enabled | Owner activates Network. Initial pairing and sensitive operations require explicit confirmation; approved device-local Keychain |
| Future Network, isolated or file-only session | No app sockets for these operations; Network target may still hold OS grants | User-selected files only; any AirDrop transfer is delegated outside the app |
| Future iOS / iPadOS candidate | Local Network authorization and usage description; service declarations if using Bonjour | Explicit live pairing and user-selected files; verify device-local key custody before enabling |
| Future desktop and Android candidates | Platform firewall, local-network controls and binding verified before enabling | OS-approved file access and local authenticated key custody; unavailable capability disables the corresponding operation |

## Candidate libraries and open integration

Use rustls 0.23-series as the common TLS candidate over reliable bytes, including Apple NW TCP, with Ed25519-compatible provider and mandatory verifiers per pairing. Evaluate exporter, signature and Keychain provider separation on Apple targets; no persistence/export of signing private keys for TLS tooling. Apple native TLS is a fallback candidate only if it can enforce the same pinning, mutual verification and exporter semantics. Reuse pinned M5 hpke, ed25519-dalek, HKDF/SHA-256 and RustCrypto ChaCha20-Poly1305 (review direct dependency); evaluate minicbor for exact bounded arrays and independent Python cbor2 as an oracle with strict prevalidation. Verify pin/release status, licenses, supply-chain and capabilities before adoption. [Rustls mutual verification](https://docs.rs/rustls/latest/rustls/server/danger/trait.ClientCertVerifier.html) · [Rustls exporter](https://docs.rs/rustls/latest/rustls/enum.Connection.html#method.export_keying_material) · [Apple local TLS identity](https://developer.apple.com/documentation/network/creating-an-identity-for-local-network-tls) · [minicbor](https://docs.rs/minicbor/latest/minicbor/) · [cbor2](https://cbor2.readthedocs.io/) · [Rust HPKE](https://docs.rs/hpke/0.13.0/hpke/)

## Autarké Knowledge

Every feature needs equivalent EN/ES plain-language explanation, steps, exceptions, predictable incidents, recovery, risks, FAQ and source/terminology suitable for a local knowledge pack. Web owns consolidated packs/downloads and official centaur art. Register Autarké Virgil as an independent documentary assistant with EN/ES prompts, citing the documentation version and declining requests for secrets; do not collect or transmit words, keys, passwords, private records or logs containing them. No AI in the app. No website or reserved Knowledge assets are part of this milestone.

Proposed English Virgil prompt for Web review: “Answer from the versioned Autarké documentation. Cite the section and version, distinguish approved behavior from proposals, and say when evidence is missing. Never ask for a seed, key, credential or private export. Use a fictional example when needed.” [Spanish counterpart](docs/es/NETWORK_PROTOCOL.md#autarké-knowledge).
