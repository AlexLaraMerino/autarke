# macOS build and verification — M4

[Español](docs/es/MACOS_BUILD.md) · [Acceptance](M4_ACCEPTANCE.md) · [Report](MILESTONE_REPORT.md)

Experimental acceptance completed 2026-12-13 on macOS 27.0.1 arm64, using fictional data. Keep real-secret and public-release gates closed. No M5 authorization.

## Build and run

Prepared requirements: Xcode 27.2 / Swift 6.4.2 (build uses Swift 5 language mode), Rust/Cargo 1.100.1 with locked cached dependencies and Python for development scripts. Target is host architecture, macOS 14+; Intel/minimum-OS execution was not tested. App runtime has no Python/Node/server/child-process dependency.

```sh
security find-identity -v -p codesigning
python3 tools/build_macos.py --profile "$AUTARKE_PROFILE" --identity "$AUTARKE_SIGNING_IDENTITY"
codesign --verify --strict --verbose=2 build/macos/Autarke.app
codesign -d --entitlements - build/macos/Autarke.app
open build/macos/Autarke.app
```

On another authorized Mac, supply its compatible Mac App Development profile and one exact valid certificate name/fingerprint. The script validates dates, OSX platform, this Mac's provisioning UDID, certificate membership, team, App ID org.autarkeproject.autarke and authorized Keychain group. It embeds the profile in Contents, signs with hardened runtime/App Sandbox and no network/debug grants, and verifies the signature. It never creates Apple identifiers/profiles, requests Apple credentials, exports signing private keys, notarizes or publishes.

The approved local profile expires 2027-12-11; its selected certificate expires earlier, 2027-09-14. The OS remains the authority for effective entitlements/Keychain access. Merely finding a profile file does not establish authorization.

Builds use cargo --offline --locked --no-default-features --features runtime --lib, linking Rust statically. Missing PATH cargo reuses the prepared ~/.cache/autarke-m2 installation. Initial tool/dependency setup needs downloads; prepared builds/runtime tests do not. No fresh-machine offline build guarantee.

Running the build script without profile/identity still creates an ad hoc UI preview and replaces the local bundle. That preview cannot perform approved DP Keychain operations and has no weaker fallback; do not use it to reproduce signed acceptance. It does not erase the separately stored vault.

## Automated and real-OS verification

```sh
python3 tools/test_macos.py
/usr/bin/sandbox-exec -f tests/offline.sb .venv/bin/python -u tests/offline_native.py
python3 tools/build_keychain_acceptance.py --identity DEF22DC597F207B240587B4646441F786245A859
build/acceptance/KeychainProbe.app/Contents/MacOS/KeychainProbe --network-denial
build/acceptance/KeychainProbe.app/Contents/MacOS/KeychainProbe --audit-files
```

The native executable tests real filesystem/FFI/clipboard and supplied-key model state, with Keychain fault cases explicitly simulated. Its unsigned -34018 probe is a negative control. The separate signed probe uses actual production services and inherited effective entitlements; no mock custody. It inspects only whitelisted nonsecret attributes and can provide encrypted app-owned fixture bytes to an independent oracle. It never exports operational keys/plaintext state and is excluded from Autarke.app.

During the two-record fictional fixture phase, its protected-read/removal scenario proved IPv4/IPv6 denial, real authenticated key retrieval and file reopen in one process. It intentionally refuses that scenario against the final empty fixture or mismatching records/root. Recreate only fictional fixtures to repeat it; archived evidence is in ignored build/acceptance. External sandbox nesting trapped the signed helper in libsecinit before main; the signed process's own App Sandbox stayed enabled and proved actual IP denial. No global OS connectivity claim.

Existing M1–M3 commands remain in [Testing](TESTING.md). Rust runtime/historical unit tests: cargo test --manifest-path core/Cargo.toml --offline --locked --features runtime. Independent vault tests need the prepared .venv/production dynamic library. Never send real roots to experimental trace adapters.

## Completed real acceptance checklist

All six original checklist areas passed within [the recorded scope](M4_ACCEPTANCE.md):

1. Random read-only 24 words, confirmations and explicitly authorized empty vault; actual protected items/metadata.
2. Close/reopen/system password/Touch ID, repeated retrieval, cancellation, silent denial and non-synchronizable/device-only attributes. This was app restart, not OS reboot.
3. Deterministic/conventional fixtures and independent recovery; real missing-key restoration/wrong-seed preservation.
4. Manual/inactivity/actual screen lock/sleep and subsequent access; visible result clearing. Timing/state fault races additionally tested at model level.
5. Candidate cancellation/confirmation/history, trash/restore/purge and freshly authenticated identity deletion. Separate canceled deletion preserved exact file/both protected accounts.
6. Native keyboard navigation and EN/ES accessible labels/legibility; owner-assisted limited Spanish VoiceOver review. Not a comprehensive accessibility certification.

Defaults were restored to 300-second activity/30-second clipboard timeouts. App is left locked with an empty public-fictional identity from the negative deletion test. Never use it for real credentials. Encrypted QA snapshot remains only as a development artifact.

## Captures and limits

`python3 tools/capture_macos.py` produces **separate, labeled simulated UI fixtures**, not authentication proof. Historical images: [Spanish onboarding](docs/screenshots/m4-onboarding-es.png), [Spanish dark credentials](docs/screenshots/m4-credentials-es.png), [English light settings](docs/screenshots/m4-settings-en-light.png). Actual acceptance used the signed app; physical methods/VoiceOver were performed or confirmed by the owner.

See the ledger for the profile-path/opaque-ACL comparison fixes, bounded log scan and remaining memory/clipboard/rollback, hardware power-loss, platform, recovery-browser, licensing/asset and independent-review limits. No production guarantee or distribution approval follows from a successful developer build.

## Experimental M5 signed build

After dependency preparation, supply the existing authorized development profile and signing identity to `python3 tools/build_macos.py --sovereign --profile <path> --identity <identity>`. Output goes to `build/macos-m5/Autarke.app`. Add `--sovereign-qa` for `build/macos-m5-qa/Autarke.app` and separate fictional local storage and Keychain service. Keep the ordinary M4 installation closed during QA. Verify with `codesign --verify --strict`. In addition to M4 grants, M5 needs user-selected read/write and app-scoped bookmarks. Verify the signed app's effective grants and run the physical authentication cases separately. [Current results](MILESTONE_REPORT.md).

## Named signed QA installations

Use `--qa-slot migration` with M4 and again with `--sovereign` for M5, in each case with the authorized profile and identity. The two builds share the explicitly fictional migration slot. For new M5 installations, use `--sovereign --qa-slot whole`, `ab`, `ac` or `bc`. The app retains the authorized bundle ID and uses a separate directory and Keychain service per slot. Quit one build before opening another with the same bundle ID, then check the display name. [Results and signed-test limits](M5_ACCEPTANCE.md).

The M5 [signed probe source](apps/macos/Tests/SovereigntyAcceptance.swift) is separate from the desktop app. Build it with `python3 tools/build_sovereignty_acceptance.py --identity <identity> --fictional-backup <signed-whole-fixture>` after building the M5 migration QA slot. The probe checks the expected dummy records before running and uses the signed QA directory only. Available modes are `--cycle`, `--restore-audit`, `--partial-export` and `--cancel-device`. Run `--interrupt-export <UUID>` to terminate the probe after the first published share, then run `--audit-interrupted-export <same UUID>` from a new process. Both operate only in an isolated scratch subdirectory.

## Signed interruption and reconciliation probes

In the signed migration probe use a fresh UUID per case. Run `--closure-stage <migration|import|device|compact> <UUID>`, expect signal exit 137, then run `--closure-audit <case> <same UUID>` in a fresh process. For enrollment, `--closure-resume` requires the matching protected authorization and `--closure-cancel` expects OS cancellation. Each run isolates its test Keychain service and directory. The dedicated signed `closure` slot accepts three already encrypted fixture parts through the probe builder's `--fixture-parts` option for UI tests.
