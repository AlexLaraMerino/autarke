# Preparation and installation

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

Prepare a repeatable installation from sourcing through recovery rehearsal. Practice first using expendable storage or a virtual machine without access to host disks.

## Learning objectives {#objectives}

Identify the target before any write, check image provenance and verify a recovery.

## How it works {#concepts}


1. Choose edition and architecture on the official site.
2. Verify the manifest or installer using vendor instructions.
3. Identify the USB drive by capacity, model and label and disconnect other media. **Writing the image erases the selected USB drive.** Use the vendor-recommended tool.
4. Boot it and identify the internal target by model and size. **Erasing or partitioning can destroy the system and data.** Stop on discrepancies and verify backups on another machine before proceeding.
5. Enable storage encryption following installer guidance and store its recovery material separately.
6. Update system and firmware using authenticated channels.
7. Use a standard daily account with separate administration where supported.
8. Install only necessary tools.
9. Create an encrypted backup and a documentation copy.
10. Rehearse restoring a file and unlocking the volume using the planned recovery medium.

### Before booting {#preflight}

Inventory disks by model, capacity and role (source, installer USB and destination). Keep a note or screenshot of identifiers without exposing serial numbers if you share it. If the interface only gives an ambiguous name, cancel and write down what is missing. Disconnect disks that are not involved when possible. Check hardware architecture and confirm the vendor guide matches the version you downloaded.

Verify the backup from a second system. A useful check includes opening a sample file and knowing how to obtain the restoring program. A VM rehearsal teaches the order of the screens, but does not check Wi-Fi, SSD or boot compatibility on the final hardware.

### Platform-specific encryption {#platform-encryption}

On Debian and other Linux distributions, the installer may offer LUKS-based encrypted storage. Review which volumes are covered and what boot requires; boot partitions may remain outside encryption. Note where the passphrase is requested and how you would recover using external media. Repartitioning or enabling encryption during installation can erase data.

On macOS, use the official FileVault workflow and check how the authorized person will recover access. On Windows, check the system edition and device policy for BitLocker or device encryption. Verify which volume is protected and where its recovery key was saved; managed devices may store it with the organization. Keep separate recovery material where appropriate and check who controls that copy.

### After the first boot {#first-boot}

Verify encryption has completed before entering sensitive material. Record the OS version, apply authenticated updates and recheck encryption, boot and permissions after restarting. Limit extensions and services to what the task requires. Rehearse restoration to a different destination with a standard account when that is the planned workflow. Note which steps required administration and when operation without it was possible.

## Practical exercise {#exercise}

Create a fictional five-line file and save its hash. Install in a test VM, record choices and repeat with the machine freshly started. Create a standard user, back up the file and restore to a different folder. Compare bytes. A VM lets you rehearse the process but cannot verify final hardware firmware or physical encryption.

## Risks, limits and common mistakes {#limits}

Recovery material stored only on the encrypted volume is useless if it becomes inaccessible. A correctly booted installer can still target the wrong disk. Never improvise disk identification or assume a copy works because its write completed.

## Frequently asked question {#faq}

**Must I erase my machine to learn?** You can practice in a VM or on expendable hardware. Do not apply destructive steps to a disk with data without verifying a recovery alternative.

## References {#references}

- [Debian · Installation media verification](https://www.debian.org/CD/verify)
- [Canonical · Ubuntu image verification](https://documentation.ubuntu.com/security/software-integrity/image-verification/)
- [Linux Mint · Installation guide](https://linuxmint-installation-guide.readthedocs.io/en/latest/)
- [Apple Platform Security · FileVault](https://support.apple.com/guide/security/volume-encryption-with-filevault-sec4c6dc1b6e/web)
- [Microsoft Learn · BitLocker overview](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/)

## Related chapters {#related}

- [Verifying software](c05-verification.md)
- [Encrypted backups](d03-backups.md)
- [Bilingual glossary](glossary.md)
