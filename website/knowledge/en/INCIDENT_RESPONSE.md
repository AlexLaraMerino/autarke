# Incident response

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## First decisions {#triage}

Stop work in a suspect environment. Preserve originals and dates, avoid irreversible changes when uncertain and limit diagnosis to version, platform, symptoms, fictional reproduction and material type. Report vulnerabilities privately to [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com); keep sensitive details outside GitHub Issues. For general guidance see [NIST SP 800-61 Rev. 3](https://csrc.nist.gov/pubs/sp/800/61/r3/final).

## I01 · Phrase exposure {#i01}

Signal: words seen, copied or sent outside the controlled environment. Isolate the source and establish an independent identity in a trusted environment. Keep access to the old vault while migrating entries and changing credentials at services, starting with recovery channels and critical accounts. Avoid reusing the phrase or backups as a new identity. Diagnose with time, device and classes of exposed material, never words. A new identity cannot revoke older copies or restore the phrase's secrecy. Seek help if you see unknown access or lose control of critical services.

## I02 · Locked device stolen {#i02}

Signal: device stolen while locked or last state unknown. Check last session and protect critical accounts from a separate system. Do not assume Touch ID, Keychain or encryption remove all risk or that remote Autarké revocation exists. Diagnose with lock state, version and available backup. Recover using R01/R02 and review service access. Seek help if state was uncertain or it contained a phrase copy.

## I03 · Unlocked device stolen {#i03}

Signal: active session, visible results or open apps when physical control was lost. Treat reachable data and sessions as potentially exposed; revoke external sessions and rotate credentials from a trusted environment. Do not rely on the timer having fired. Diagnose with timing, session, clipboard and open material without transcribing values. Restore separately afterward. Seek help for affected sensitive accounts or transactions.

## I04 · Suspected malware {#i04}

Signal: unexpected installs, unknown extensions or unrecognized access. Stop sensitive operations and preserve minimal diagnostics under your plan. Avoid entering the phrase, unlocking the vault or changing passwords on the suspect device. Record version, symptoms and time window; recover from verified copies in a trusted environment and rotate exposed items. Escalate if scope or persistence cannot be bounded.

## I05 · Single password exposed {#i05}

Signal: password copied to an inappropriate channel or service alert. Change it and revoke sessions at the service from a trusted device. If deterministic, prepare and confirm the local revision only after verifying the external change. A single password is not evidence that the root was exposed; avoid reuse. Diagnose using a service alias, entry type and last confirmed revision. Expand scope on reuse or unauthorized access and seek help if account recovery is blocked.

## I06 · Sector key exposed {#i06}

Signal: reliable evidence of exposure in export, memory or traces. Isolate the source and identify the sector only. Password derives with parameters; Vault opens matching vaults with their data; Backup opens envelopes and may expose still-encrypted Ledger; History opens events; M5 Authority can certify and sign manifests or cuts; Device signs within its certificate; Sync and Discovery are future-design material without approved network operation. Do not infer access to other sectors or implemented revocation. Migrate identity and rotate affected assets as appropriate. Seek specialist help when the class is uncertain or Authority is affected.

## I07 · Encrypted envelope stolen {#i07}

Signal: missing copy or unauthorized download. Identify versions and whether the phrase or Backup key may have leaked. Keep another copy, test recovery and watch accounts. Do not upload the backup for inspection. Diagnose with format, date and Ledger inclusion; external metadata may be visible. Use I01 if phrase exposure is plausible and I06 for possible key exposure. Replacing a backup does not erase the stolen copy.

## I08 · M5 share stolen {#i08}

Signal: one or more shares outside your control. Identify count and set labels without sharing data. One share cannot reconstruct; two compatible shares reconstruct only ciphertext. If the phrase was exposed, two shares or a whole file increase the impact. Verify remaining pairs and create a new practice set without mixing versions. Avoid publishing shares or assuming a new set invalidates stolen copies. Seek help if the phrase is missing too, one share remains or exposure cannot be counted.

## I09 · Backup tampering {#i09}

Signal: digest mismatch, unexpected older version or authentication failure. Preserve the original, work on copies and compare with a separately trusted digest or head. Perform structural and cryptographic verification. Do not bypass checks or discard versions. A valid older backup may pass without a freshness reference; its timestamp does not establish recency. R11 covers alternatives. Escalate if tampering threatens your only recovery path.

## I10 · Dependency vulnerability {#i10}

Signal: verifiable upstream notice or private report. Check lockfile version, platform, features and reachability before changing anything. Preserve a copy, apply changes only from a trusted source and rerun fictional tests. Avoid random branches or posting sensitive details in issues. Record version and symptoms without full logs. Contact the private channel if a real use is affected or a verified patch is unavailable.

## I11 · Secret shared with an LLM {#i11}

Signal: phrase, key or password sent through chat, file, OCR or log. Stop exchanges, do not repeat it or send more material. Classify data without copying it: phrase I01, key I06, password I05. Deleting a conversation does not guarantee deletion of copies, telemetry or backups. Retain nonsensitive context only and escalate uncertain or critical exposure.

## I12 · Provider disappears {#i12}

Signal: website, repository or app disappears or stops being maintained. Use retained versions and hashes, consult portability and test vectors before trusting a replacement. Avoid sites requesting secrets or claiming unverified compatibility. Diagnose with release identifier, interface and formats. Keep originals and seek specialist help if no compatible reader verifies.
