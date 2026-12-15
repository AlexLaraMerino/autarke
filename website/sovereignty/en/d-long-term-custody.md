# Long-term custody

W2 · v1.0 · 2026-12-15

## Objective {#objective}

Design a backup you can recover after losing a device, medium or location.

## Core concepts {#concepts}

Keep seeds out of photos and messages. Choose media for humidity, fire, decay and physical access risks. Use separate locations to avoid correlated losses. Protect copies from unauthorized access and check readability.

## Plain-language explanation {#explanation}

An encrypted backup protects content while its key stays secret. A 2-of-3 scheme tolerates one missing fragment as long as two valid fragments and the remaining recovery requirements are available.

## Technical application {#technical}

| Method | What it distributes |
| --- | --- |
| Secret sharing | Shares generated from a secret using a threshold scheme. |
| Encrypted backup distribution | The already encrypted backup. Reconstructing it still requires the decryption key. |

Cutting up a word list does not itself provide the guarantees of a threshold scheme. Record formats, versions, tools and recovery requirements. Repeat rehearsals with test data and after migration, before retiring old copies. Leave a succession plan with instructions and roles without collecting all secrets in one document.

## Fictional example {#example}

Mar stores three test backup fragments separately and rehearses recovery using two and the test key. Another person checks that the instructions identify the right tool.

## Risks {#risks}

Two fragments can be compromised together. You can also retain every fragment and lose the key, reader or instructions.

## Common mistakes {#mistakes}

Counting copies in the same location as independent, keeping instructions only inside the backup or migrating without checking the result.

## Frequently asked questions {#faq}

**Does each fragment contain part of the seed?** It depends on what you distribute. Encrypted backup fragments reconstruct ciphertext. Secret shares reconstruct that secret.

## References {#references}

- [SLIP-0039 · threshold mnemonic shares](https://github.com/satoshilabs/slips/blob/master/slip-0039.md)
- [NIST · data integrity and recovery](https://www.nccoe.nist.gov/publication/1800-11/VolA/index.html)
