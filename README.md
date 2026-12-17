# Autarké

**Current status.** M0–M5 are experimental. M5 passed the recorded acceptance on 15 December 2026 within its documented scope. M6 is paused and M7 has not started. Use fictional data only. Autarké has had no independent audit and use with real credentials is not authorized.

Autarké holds no secrets and provides no central recovery. Losing the required materials can make recovery impossible. Virgil 1.1.0 is experimental guidance for reading the documentation. Model answers can be incorrect. Check procedures against Knowledge and the specifications. [Security policy](SECURITY.md) · [Risks](RISKS.md) · [M5 acceptance](M5_ACCEPTANCE.md)

[Español](docs/es/README.md) · [Index](README.md)

**Your seed. Your passwords. Your freedom.**  
**Free. Private. Independent.**

Autarké is a planned offline, self-custodied credential manager. It aims to regenerate passwords deterministically and recover data without the original application or a service provider.

## Actual status

M1 has an owner-approved derivation specification. M2 has experimental independent Rust and Python implementations, 27 fixed public vectors and passing offline interoperability tests (4875 cases per implementation). M3 now provides an unreleased standalone bilingual [recovery HTML](recovery.html) and traceless [terminal entrypoint](recovery_cli.py). No production or stable release exists; M4 now adds experimental native code and encrypted storage, with real key-custody acceptance passed on the recorded Mac. No independent audit has occurred. Use fictional public data only. See [Testing](TESTING.md) and [Milestone report](MILESTONE_REPORT.md); test evidence is not a general security guarantee.

## Confirmed product requirements

- Always free, fully open source as a project objective; funding exclusively through voluntary Bitcoin donations. No subscriptions, ads or premium features.
- No project-operated servers, telemetry, data collection or external user registration; all essential operations must work offline.
- Recoverability independent of Autarké, bilingual English/Spanish material and interfaces, English-only code and technical identifiers (`autarke`).
- No permanent storage of the mnemonic, original entropy, PRK or sovereign private keys; operational keys protected by the OS.
- macOS first. Protocol and independent recovery precede application development.

The owner approved MIT for the engine, independent implementations, recovery tools and original vectors, GPL-3.0-only for official clients, and CC-BY-SA-4.0 for documentation. See [Licensing](LICENSING.md) for all components and the founding commitment, [Trademark policy](TRADEMARKS.md), [Contributing](CONTRIBUTING.md) and [Publication readiness](docs/licensing/PUBLICATION.md). Public distribution remains pending.

## Read next

| Document | Purpose |
| --- | --- |
| [Manifesto](MANIFESTO.md) | Mission and boundaries |
| [Specification](SPECIFICATION.md) | Draft protocol and release blockers |
| [Security](SECURITY.md) | Development and disclosure policy |
| [Risks](RISKS.md) | Plain-language limitations |
| [Threat model](THREAT_MODEL.md) | Assets, adversaries and trust boundaries |
| [Architecture](ARCHITECTURE.md) | Small initial design and key lifecycle |
| [Network](NETWORK.md) | Future local synchronization design |
| [Roadmap](ROADMAP.md) | Ordered milestones and acceptance criteria |
| [Decisions](DECISIONS.md) | Confirmed requirements, proposals and open questions |
| [Testing](TESTING.md) | Vectors and offline reproduction |
| [Milestone report](MILESTONE_REPORT.md) | Changes, results and remaining decisions |
| [Third-party notices](THIRD_PARTY_NOTICES.md) | Wordlist provenance and licenses |

## Initial repository structure

English documents live at the root; Spanish counterparts live in `docs/es/` with the same filenames. `core/` contains the experimental Rust library and test adapter with Cargo.lock; `reference/python/` contains the independent reference, pinned requirements and bundled English wordlist; `tests/` contains read-only verification and `tests/vectors/` contains fictional intermediate results. See [Testing](TESTING.md) for setup and offline commands.

No database has been added. Native source now lives in `apps/macos/`. `recovery/` contains the independent JavaScript engine, bilingual UI, style/template sources and traceless CLI core; `tools/build_recovery.py` deterministically builds `recovery.html`, its CSP hashes and companion checksum. See [macOS build](MACOS_BUILD.md) for the experimental native target. The local `.venv/` and Rust build outputs are ignored. Build preparation downloads dependencies; runtime tests do not require a connection.

## Recovery warning

The mnemonic alone does not identify services, usernames, revisions or profiles, and cannot regenerate random passwords or notes. Preserve recovery metadata and encrypted backups separately. Never reuse a Bitcoin wallet mnemonic or use public test mnemonics for real accounts.

## Local recovery experiment and official domain

Open `recovery.html` directly in a compatible browser; no server or adjacent files are needed for the HTML. Only public fictional seeds are authorized. For terminal recovery with the repository and prepared Python environment: `.venv/bin/python recovery_cli.py --lang en` (or `--lang es`). See [Testing](TESTING.md) for reproduction and browser limitations.

The owner identifies `autarkeproject.org` as the official domain, acquired 10 December 2026. This is a documentation record; no website, DNS or public release has been deployed.

## M4 native experiment — accepted locally

The signed SwiftUI/Rust application passed real experimental acceptance on 2026-12-13. [Build/run](MACOS_BUILD.md), [vault format](VAULT_FORMAT.md), [actual/simulated evidence](M4_ACCEPTANCE.md) and [report](MILESTONE_REPORT.md) define the scope. Password/Touch ID access, cancellation, app restart, restoration/missing-key repair, credential management, screen/sleep/idle lock and deletion were tested with fictional data. Recovery outputs remain unchanged.

The signed application remained experimental after M4 acceptance. The recorded test used an empty fictional identity. See the M5 section below for the next acceptance scope and [brand provenance](TRADEMARKS.md) for the visual identity.

## Experimental M5

The separately built sovereignty tab supports portable backups, 2-of-3 shares, restoration and encrypted history. A Python terminal tool provides independent recovery. Start with the [recovery guide](SOVEREIGN_RECOVERY.md) and check the [validation status](MILESTONE_REPORT.md) before running tests with fictional data.
