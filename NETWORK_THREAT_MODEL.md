# M6 network threat model

[Español](docs/es/NETWORK_THREAT_MODEL.md) · [Existing threat model](THREAT_MODEL.md)

Protect seed and device private keys, live credentials, accepted authority head/revocations, epoch keys and current DAG integrity. Boundaries include hostile local links and files, OS custody, transient unlocked process, independent sovereign ceremony, external services where credentials are used and local encrypted storage that can be copied or rolled back.

| Scenario | Required response | Residual risk |
| --- | --- | --- |
| Passive LAN/radio observer | No stable advertised ID/name/cert; ephemeral tokens; TLS and HPKE; limited interfaces | Service/MAC/interface/IP/timing/length and OS background traffic; linkability remains |
| Active intermediary, QR replay/substitution, spoofed beacons | Exact pins and transcript/channel binding, TLS signatures, dual transport proof, short one-use QR and SAS, bounded discovery | Optical relay, compromised authorized user/endpoint, comparison error or intentional owner approval |
| Fake certificates or key substitution | Pinned M5 manifest, roster binding and exact wrap recipient; reject inactive/unknown keys | Seed theft can authorize arbitrary devices; rotate identity and external passwords |
| Compromised authorized installation | Permission check, signed changes, no automatic sensitive conflict resolution | Can copy all accessible plaintext, keys and historical values it sees; can make plausible signed edits or withhold |
| Revoked device and long partition | Known cut + reject future access, new independent epoch, same-device reincorporation under completely new keys | Unseen revocation, pre-cut possession, exposed Password Key or known service password; rotate affected external credentials |
| Forks of Authority / rollback | Freeze incompatible signed heads; explicit union of revocations; pin known descendant | Fresh restore lacks proof of latest head; whole-device rollback may erase remembered anchors |
| Missing/out-of-order events or sync crash | Validate closure, bounded staging, atomic vault/DAG/Ledger, authenticated readback | Lost availability/snapshots and unknown withheld suffix; no guaranteed delivery |
| Malformed frames / exhaustion | Parse bounds, quotas, state caps, cooldown, signed admission | Local DoS and low-storage availability limits |
| Device loss or partial epoch key loss | Independently usable M5 backups, alternate authorized peers or distinct recovery companion | Random epochs need intact wraps/companion; seed alone cannot recreate them |
| VPN, virtual adapters, DNS, routers, OS changes | Explicit route/interface policy, traffic capture and documented refusal | OS or hardware may defeat observation/inference; disable on unsupported path, Offline is stronger |
| Archive growth or copies | Bounded operational log and new-epoch checkpoint, retire keys and avoid raw historic state; P-09 remains applicable | Copies, crash/swap/SSD and hostile authorized peers can retain data; no guaranteed physical erasure |
| Manual transfer / AirDrop | Self-contained HPKE and signed recipient/head, reject replay/oversize | Store/forward can track, withhold, corrupt or remove ciphertext; no promise AirDrop stays offline |

M6.1 is a design review. No audit, privacy guarantee beyond the tested boundary, or quantitative anonymity claim. Verify with [Network test plan](NETWORK_TEST_PLAN.md).
