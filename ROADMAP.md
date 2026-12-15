# Roadmap

## Current milestone · 2026-12-15

M5 was [experimentally accepted](M5_ACCEPTANCE.md). M6 is paused during L0 and website work. The [protocol draft](NETWORK_PROTOCOL.md) and [approval items](DECISIONS.md#m61-review-decisions) are ready for owner review. Each later step requires its own authorization.

| Phase | Result required |
| --- | --- |
| M6.1 | Owner reviews formats, boundaries, risks and permission matrix |
| M6.2 | Independent format and authority fixtures, tested transactional state with no Offline regression |
| M6.3 | Verified local routing, mutual TLS, discovery, network-denial and capture evidence |
| M6.4 | Actual pairing, conflict and file UX tests, plain and official-centaur QR scans |
| M6.5 | Adversarial multi-installation recovery, partitions, revocation and epoch/checkpoint closure |

[Detailed acceptance gates](NETWORK_TEST_PLAN.md). M7 and Autarké Web remain future work.

## L0 — licensing approved

[Licensing policy](LICENSING.md) and [publication readiness](docs/licensing/PUBLICATION.md). MIT covers reusable components and website code, GPL-3.0-only covers official clients, and CC-BY-SA-4.0 covers documentation, Knowledge and Virgil. The brand follows its [own policy](TRADEMARKS.md). Complete notices and review the final package before requesting separate publication authorization.

## Historical material

[Español](docs/es/ROADMAP.md) · [Index](README.md)

Status: M4 experimentally accepted · Updated: 2026-12-13

No dates or staffing assumptions are committed. Advance by evidence, not by creating all proposed components at once.

| Milestone | Work and acceptance gate | Current status |
| --- | --- | --- |
| M0 — Foundation | Ten documents in both languages, consistent status labels, initial design review and explicit unresolved decisions | Draft created; owner review pending |
| M1 — Exact derivation protocol | P-01–P-04 approved by owner; exact bytes, grammar and failure rules documented and locally reviewed | Complete for experimental derivation; no independent audit |
| M2 — Independent derivation | Rust/Python match 27 fixed vectors and 4875 cases each; 8 Rust and 15 Python unit tests, all under OS network denial | Local acceptance passed; experimental only |
| M3 — Independent recovery | Standalone bilingual HTML/Web Crypto and traceless CLI; 27 frozen vectors, 128 additional three-language derivations, local browser/CSP and OS IP-denial tests | Experimental local acceptance passed; Firefox limitation and release review remain |
| M4 — Local macOS vault | SwiftUI/Rust, verified OS custody, authenticated storage, root-free ordinary use, sensitive confirmations and bilingual UI; corruption/crash/recovery tests | Experimental acceptance passed 2026-12-13; fictional data only |
| M5 — Sovereign artifacts | Reviewed `.autarke` backup format, seed-plus-file full recovery, append-without-read history and deletion/retention policy; cross-tool recovery tests | Open · [signed acceptance evidence and outstanding cases](M5_ACCEPTANCE.md) |
| M6 — Local network | Reviewed pairing and device authorization, random epochs, revocation, explicit conflicts and partition/rollback tests; no mandatory servers | Future |
| M7 — Autarké CLI/TUI | Full native Rust client without a GUI, target x86-64/ARM64, isolated offline mode, usable on a dedicated identity computer and independent of app stores | Future |

M3 initially covers individual deterministic recovery; full vault recovery needs the format and storage work in M4–M5. Do not advertise one as the other.

## Immediate next work

M4 real acceptance is complete within [the recorded scope](M4_ACCEPTANCE.md). Preserve recovery compatibility and keep real-secret/public-release gates closed. M5 was authorized on 2026-12-14. See the M5 implementation report for acceptance evidence and outstanding cases. Centaur provenance, distribution terms, independent review and broader platform/accessibility coverage remain pending.

## Public release gate

Complete the [L0 release review](docs/licensing/PUBLICATION.md) and resolve distribution channel constraints, establish a security contact, review the implementation independently, verify offline recovery and key handling, and publish bilingual limitations. No real-user trial is authorized by the existence of this roadmap. A closed gate must remain visible.

## Deferred on purpose

No wallet, website, post-quantum implementation, Internet relay, server infrastructure, external-storage integration or generic event framework now. Add an item when a concrete milestone requires it. Post-quantum risks and future version migration remain documented in Risks and Decisions.

## Future digital sovereignty site

Bilingual educational guides on self-custody, privacy by design, dedicated offline computers, independent recovery, separating Bitcoin and Autarké seeds, responsible backup retention and transparent risks. Bitcoin inspires the philosophy. Autarké Authenticator/TOTP remains an uncommitted idea.

## M5 closure status

M5 remains active while the outstanding security checks in the [closure validation record](M5_ACCEPTANCE.md) are completed. The provisional acceptance of the earlier cryptographic and four signed restore results stands.
