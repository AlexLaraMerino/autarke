# Recovery matrix

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## How to read the matrix {#read}

**R** recoverable within the indicated material. **P** partially recoverable. **C** conditional. **N** not recoverable with those materials. **V** not verified as a standalone operational procedure. Assumes your own supported, intact copies; follow linked cases when uncertain and preserve originals.

## Materials and results {#matrix}

| Material | Deterministic | Conventional | Metadata | Revisions | Ledger | Local settings | Device key | Case |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Phrase + exact parameters | R | N | P | C | N | N | N | [R07](RECOVERY_GUIDE.md#r07) |
| Phrase without parameters or copies | N | N | N | N | N | N | N | [R07](RECOVERY_GUIDE.md#r07) |
| Authorized working device without phrase | R | R | R | P | N | C | C | [R05](RECOVERY_GUIDE.md#r05) |
| Phrase + authenticated full M5 backup | C | C | R | P | C | N | N | [R01](RECOVERY_GUIDE.md#r01) |
| Phrase + two compatible authenticated shares | C | C | R | P | C | N | N | [R02](RECOVERY_GUIDE.md#r02) |
| Phrase + one share without other copy or parameters | N | N | N | N | N | N | N | [R04](RECOVERY_GUIDE.md#r04) |
| M5 backup without phrase or working device | N | N | N | N | N | N | N | [R06](RECOVERY_GUIDE.md#r06) |
| Phrase + compatible historical M5 backup | C | C | P | P | C | N | N | [R11](RECOVERY_GUIDE.md#r11) |
| Phrase + standalone encrypted history | N | N | N | N | V | N | N | [R17](RECOVERY_GUIDE.md#r17) |

## Conditions {#conditions}

A backup can only return what it contains. Deterministic entries require their parameters and conventional entries their saved value. Retained sets may not cover all prior revisions. Ledger requires the phrase and included events. Local settings on the working device can only be consulted there. Its installed device key is locally usable after authorization; this workflow does not export it. M5 restore creates a newly certified device identity. `V` avoids implying a generic standalone Ledger import.
