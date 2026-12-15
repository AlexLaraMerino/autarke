# The sovereign computer

W2 · v1.0 · 2026-12-15

## Objective {#objective}

Set up a dedicated environment based on your risks and ability to maintain it.

## Core concepts {#concepts}

A dedicated computer reduces exposure to daily email, browsing and applications. Choose hardware you can update, reinstall and replace. Consider firmware support, encryption and replacement parts.

## Plain-language explanation {#explanation}

Use a supported operating system compatible with your equipment and tools. Decide whether you need permanent isolation or disconnection during specific tasks. Control physical access and protect installation and backup media too.

## Technical application {#technical}

1. Obtain the official image and verify the checksum manifest’s signature using an authentic key.
2. Check the image hash against the signed manifest.
3. Install and record the version. Apply the same verification criteria to future updates.
4. For file transfers, define the formats and media you need. Disable automatic execution and validate files before opening them.

## Fictional example {#example}

Iván uses a dedicated laptop to rehearse recovery with fictitious data. He keeps verified installation media and checks how to apply updates without breaking the procedure.

## Risks {#risks}

Isolation cannot prevent malicious USB devices, compromised firmware or physical access. Offline computers may miss patches and lose access to documentation or verification tools.

## Common mistakes {#mistakes}

Trusting a hash obtained from the same channel without checking authenticity. Mounting unknown media or disconnecting without a maintenance plan.

## Frequently asked questions {#faq}

**Does Autarké configure the computer?** This guide covers general practices. See [Applications](../../applications/index.html) for the project’s experimental capabilities.

## References {#references}

- [Debian · verifying installation media](https://www.debian.org/CD/verify)
