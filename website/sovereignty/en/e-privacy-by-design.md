# Privacy by design

W2 · v1.0 · 2026-12-15

## Objective {#objective}

Reduce exposed information and choose safeguards for concrete threats.

## Core concepts {#concepts}

Data minimization limits collection, copies, retention and recipients. Telemetry can reveal identifiers, timing and usage without collecting content. Define what you protect, from whom and what access they have.

## Plain-language explanation {#explanation}

Keep devices updated and locked. Verify unexpected requests through another channel. For open-source software, distinguish permission to inspect, actual review and binary authenticity. Verify provenance and signatures where available.

## Technical application {#technical}

Restrict local network services to the devices that need them. Authenticate endpoints and encrypt where risk warrants it. Encryption does not necessarily hide size, timing or endpoint identities and cannot protect data as a compromised device reads it. Quantum computing threatens certain public-key mechanisms. NIST has published post-quantum standards, and urgency depends on the required confidentiality period and the mechanisms you use.

## Fictional example {#example}

Eva notes that an inventory app does not need location. She disables that permission and checks what information appears in a test export.

## Risks {#risks}

Malware can read decrypted data. Social engineering can persuade a user to hand it over. A shared local network can allow unexpected access if you implicitly trust other devices.

## Common mistakes {#mistakes}

Keeping logs indefinitely, equating public code with an audit or installing new tools without verifying their origins.

## Frequently asked questions {#faq}

**Does encryption make me anonymous?** No. A third party might observe who you communicate with or correlate activity using metadata. See also the [foundations](../a-fundamentals/index.html#concepts).

## References {#references}

- [NIST · minimization](https://csrc.nist.gov/glossary/term/minimization)
- [NIST · FIPS 203](https://csrc.nist.gov/pubs/fips/203/final)
