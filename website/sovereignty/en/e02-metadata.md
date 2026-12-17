# Telemetry and metadata

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

Even when a service cannot see content, other data can reveal habits and relationships. Minimizing collection and retention reduces potential exposure.

## Learning objectives {#objectives}

Find metadata in a fictional file and distinguish local logs, telemetry and network requests.

## How it works {#concepts}

Telemetry records use or operation, for example versions, failures and actions. IP addresses, stable identifiers and activity timing can correlate sessions. Photos and documents may carry location, author, internal names or history. Infrastructure operators may retain logs even when the application adds no telemetry. Distinguish what leaves the device, who receives it and how long it remains.

## Practical exercise {#exercise}

Prepare a fictional document with a sample author. Inspect properties in a local editor, export a copy with the metadata the tool can remove and check the copy. For a local site inspect the network panel and distinguish deliberate link navigation from automatic resource loading.

## Risks, limits and common mistakes {#limits}

Removing a visible field does not remove hidden metadata or recall shared copies. Timing or file names may identify an activity. Avoid uploading private files to an opaque cleaning service.

## Frequently asked question {#faq}

**Does removing telemetry eliminate logs?** Logs can remain on servers, at network providers and on the device. Ask separately about each layer.

## References {#references}

- [NIST · Privacy Framework](https://www.nist.gov/privacy-framework)
- [EFF · Your security plan](https://ssd.eff.org/module/your-security-plan)

## Related chapters {#related}

- [Privacy, security and anonymity](e01-privacy.md)
- [Malware and compromised devices](e04-malware.md)
- [Bilingual glossary](glossary.md)
