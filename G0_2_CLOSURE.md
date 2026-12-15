<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->
# Autarké G0.2 · Git privacy and publication review

[Español](docs/es/G0_2_CLOSURE.md) · 15 December 2026

G0.3 updates Git status and replaces the external HKDF and HMAC cases. [G0 closure](G0_CLOSURE.md)

**Initial commit.** `b6478ed41a61deebdab436bb16e7ff171f5586f020b0bfda1e242074ab7204e5`. The author and committer use Alejandro Lara <109611424+AlexLaraMerino@users.noreply.github.com>. Git configuration was updated in this repository only. The previous and revised commits have the same message and the exact 182-path tree `d86e6153bdc15de7d449f8cf211df5a7cfb40d21ee52aec5b3f214c5a51d6aa9`. The repository uses SHA-256, with `main` and the official `origin` preserved. Only `main` reaches the revised root. The prior object remains local and is outside all publication refs. The official vulnerability mailbox is [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com). Send reports privately and keep sensitive details out of GitHub Issues. [Security policy](SECURITY.md)

**Third-party notices.** The Trezor MIT notice is reproduced for the two verified BIP39 cases. Ed25519 has a direct corpus credit and the original source's public-domain statement. The applicability of the historical IETF terms to the HKDF and HMAC data as embedded remains open. Keep the official cases locally while obtaining confirmation, or authorize independently verified replacements with equivalent coverage. The two original HPKE cases and all current tests are preserved. [Source-by-source review](THIRD_PARTY_NOTICES.md) · [Component inventory](docs/licensing/COMPONENTS.md)

**Publication inventory.** The [184-path candidate index](docs/licensing/PUBLICATION_FILES.txt) includes two new closure reports and the documentation changes listed below. The committed tree still has 182 paths. The index and all reachable commit content were reviewed for private paths, credentials and unauthorized addresses. The previous personal email is absent from both. The obsolete commit stays outside the publication set. [Secret review](docs/licensing/SECRET_REVIEW.md)

**Regression.** The source-only export passed 8 default Rust tests, 17 Sovereign unit tests, the offline runner with 10 Python/Rust tests and native Swift filesystem/FFI scenarios, 40 Python tests, 4,875 Rust/Python cases per implementation and the JavaScript suite. Both frozen derivation v1 and M5 digests match. The existing `sovereign::interpolation` doctest reproduced E0433 with `sovereign` and passed under the diagnostic `sovereign,gf256/thread-rng` configuration. Production configuration remains unchanged. W2 passed install, build and test from the export, including 57 pages, 2,184 local references, 56 reciprocal language links and 20 contrast pairs. The staged changes are exclusively documentation and the plain-text inventory.

**Vercel settings.** Repository `AlexLaraMerino/autarke`, preset `Other`, root `website`, install `npm ci`, build `npm run build`, output `dist`, production branch `main`, future domain `autarkeproject.org`. Local validation confirmed the build and its `noindex, nofollow` review directives. These directives ask cooperating crawlers to avoid indexing and following links. Access control is separate. [Build configuration](https://vercel.com/docs/builds/configure-a-build)

**Owner decisions.** Approve any subsequent documentation commit separately. Confirm permission for the two remaining RFC cases or authorize equivalent replacements. Complete the independent review, accept W2 before public web release and expressly authorize publication. The macOS channel remains a binary-distribution decision. No push, deployment or DNS change was made. M6 is paused.

## Exact staged paths

```text
G0_2_CLOSURE.md
L0_CLOSURE.md
SECURITY.md
THIRD_PARTY_NOTICES.md
docs/es/G0_2_CLOSURE.md
docs/es/L0_CLOSURE.md
docs/es/SECURITY.md
docs/es/THIRD_PARTY_NOTICES.md
docs/licensing/COMPONENTS.md
docs/licensing/DEPENDENCIES.md
docs/licensing/PUBLICATION_FILES.txt
docs/licensing/SECRET_REVIEW.md
```
