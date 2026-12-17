# Encrypted backups

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

A backup has a restoration route and usually some history. Synchronization replicates state and can propagate deletions or corruption.

## Learning objectives {#objectives}

Distinguish backup from sync. Verify restoration of a previous version.

## How it works {#concepts}

Combine authenticated encryption, versions and at least one copy the main device cannot continuously overwrite if your risk calls for it. Encryption and authentication serve different purposes: confirm that the tool verifies integrity before returning data. Record format, reader, version, key location and parameters. Plan for the key itself to be lost or unavailable.

## Practical exercise {#exercise}

Back up two versions of a fictional folder. Disconnect one medium, delete a practice copy and restore the earlier version to a separate directory. Compare hash and file count. Try a wrong fictional key and confirm failure without presenting data as valid.

## Risks, limits and common mistakes {#limits}

Keeping the key beside the backup helps recovery and exposure alike. A copy requiring vendor sign-in can depend on a lost account. Avoid restoring over the only version you can still inspect.

## Frequently asked question {#faq}

**Do more versions always help?** They widen the recovery window. They also retain old information, consume space and complicate expiry and access.

## References {#references}

- [CISA · StopRansomware guide](https://www.cisa.gov/stopransomware/ransomware-guide)
- [RFC 5116 · Authenticated encryption](https://www.rfc-editor.org/rfc/rfc5116.html)
- [NIST SP 800-34 Rev. 1 · Contingency planning](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-34r1.pdf)

## Related chapters {#related}

- [What preserving a secret means](d01-secret.md)
- [Recovery drills](d07-drills.md)
- [Bilingual glossary](glossary.md)
