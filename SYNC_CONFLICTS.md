# Deterministic reconciliation and sensitive conflicts

[Español](docs/es/SYNC_CONFLICTS.md) · [Event grammar](SYNC_EVENT_FORMAT.md)

For each record maintain maximal admitted tips by ancestry including its snapshot parent where applicable. Merge equal semantic values by exact CBOR bytes, preserving all causal tips. For a finite graph, derive the set of unordered changes per group from operations reachable at the selected tips (ancestors dominated by a later write to the same group do not compete). For descriptive fields 0..4, compatible disjoint writes commute; equal concurrent writes collapse for display. Different concurrent values for the same field display as a conflict. Treat the whole secret tuple as one indivisible field; never combine domain, exact username, profile, revision or conventional password from different events. Lifecycle is a separate group with dependency on all record edits. An unobserved, concurrent lifecycle transition versus any field edit is a conflict, including trash/edit, restore/edit and purge/edit; equivalent concurrent lifecycle actions with no intervening incompatible edit converge. Process the entire admitted graph and explicit resolutions, not linear arrival, dates, hashes in lexical order or maximum revision.

Treat the snapshot parent as the initial full assignment. Create and resolve assign every group; a null resolution assigns purged lifecycle and no field values. Edit assigns only its listed groups. Trash, restore and purge assign lifecycle only; a purged projection has no fields. An edit's preconditions use its own parent closure, even when the recipient already has other tips.

| Concurrent scenario | Result |
| --- | --- |
| Favorite and note, different peers | Merge independent fields, preserve both heads |
| Same note byte-for-byte | One visible value, retain both parents |
| Two different notes | Show alternatives; require choice |
| Same derivation tuple on two confirmed renewals | Equal payload convergence |
| Revision 8 to 9 versus 8 to 10 or changed domain/profile | Secret conflict; never choose the larger revision |
| Different conventional passwords or incompatible kind changes | Secret conflict |
| Rename versus password change | Merge if lifecycle stays compatible |
| Trash/purge versus edit/renewal, restore versus purge | Freeze credential; user decides whether the live record, trash or purge is intended |
| Two different signed resolutions, or resolution concurrent with late incompatible edit | Reopen with union of maximal tips; require another resolution |

An evaluation at specified parents includes exactly their ancestor closure. An explicit resolution refers to all versions at issue; writer must include all locally known maximal tips in `seen=parents`. Receiver validates that those parents truly conflict and that the payload is a valid explicit record/purge. A receiver with additional maximal tips retains them and recomputes conflict; do not reject a valid older resolution solely because receiver knows more. An event that was created independently on a compatible branch may remain valid, with its incompatible result surfaced after convergence. Unresolved slots retain authenticated exact bytes until checkpoint/limits. If graph or budget cannot represent all tips (32 parent cap), suspend writes for that credential and require a reviewed sovereign checkpoint explicitly handling all versions; no subset resolution to hide versions.

In sensitive conflict the ordinary default password view, copy, background use and autofill for that credential are blocked. The UI shows provenance/branch labels and nonsecret summaries. After explicit user selection and approved local authentication, an individually labeled candidate can be revealed/copied for manual service verification, never used automatically; a purged candidate has no value. Preserve prior clipboard expiry and lock clearing. Descriptive-only conflicts allow the uniquely determined sensitive tuple and lifecycle to be used with a visible warning. Never suggest the actual password at a website was changed by syncing. A resolution stages the chosen valid state, requires confirmation, and commits atomically with the DAG and policy-selected M5 Ledger. Show a renewed conflict if another branch arrives.
