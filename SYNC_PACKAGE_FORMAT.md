# Encrypted file and link framing v1

[Español](docs/es/SYNC_PACKAGE_FORMAT.md) · [Common encoding](NETWORK_PROTOCOL.md)

## Manual package

Extension `.autarkesync`. Bytes `"AUTKSYN\0"[8] || u16be(1) || u32be(N) || signed_kind6[N]`. Reject unknown magic/version, length 0 or >32 MiB, truncation/trailing bytes and duplicate object IDs. Kind 6 body `[mid:b32,pid:b32,head:b32,recipient_cert:b32,sender_cert:b32|null,purpose:u8,enc:b32,ct]`. pid is independent CSPRNG. Purpose 0 is an Authority-signed bootstrap (sender null) to an already certified recipient; permitted objects are certificates, authorities, that recipient's wrap and checkpoint. Purpose 1 is signed by a device active with permission 0 on that head, recipient also active and certified there; requires permission 2 if including a snapshot. Purpose 1 can carry current declarations, recipient wrap already signed by Authority, named snapshot and events. Sign before file publication; actual object-level signatures and permission checks still apply. Recipient is verified exactly before opening. If the head is unknown, the pinned Authority can verify its bootstrap directly; a device-signed unknown head cannot grant access, remains staged until its public declarations and cert path are independently verified. No root adoption from file alone.

Use HPKE to recipient transport public key, `info=D("package")`, AAD `D("package-aad")||C([1,mid,pid,head,recipient_cert,sender_cert,purpose])`. Version and total wrapper length are checked structurally; the signed canonical body and HPKE bind all semantic fields including protocol version, not filenames. Plaintext `C([1, [[object_type:u8, bytes:bstr],...]])` order by `(object_type,H(bytes))` ascending, ≤4096 entries; 1=kind1 certificate, 2=kind2 authority, 3=kind3 event, 4=kind4 wrap, 7=snapshot. Check complete validated dependencies before applying any batch; missing valid prerequisites can be staged within budgets and reported with no changes to current state. Verify package ID and auth state; duplicate exact hash is a no-op, different ciphertext under same sender/head/pid is rejected. Cache at most 4096 accepted package IDs for current head; if evicted, full authority/event/checkpoint dedup still prevents mutation on replay. Reject foreign recipients, stale known heads, over-limit batches and unexpected content. Import explicit from file; no plaintext temp file. A file can be copied by USB/AirDrop without trusting transport; AirDrop, names, size, times and paths may leak metadata. Header contains no user name; signed outer includes cert digests and can correlate packages. Avoid shared folders carrying these files by default.

After a head change, the Authority can prepare purpose 0 files for each active recipient that may be offline. Deliver them by explicit local file exchange. A chain too large for one file can be split into independently signed purpose 0 files for the same head and recipient. Verify and stage public prerequisites across files under the public-chain budget, and apply only after the complete chain, recipient wrap and checkpoint validate. Purpose 1 can deliver material for a head the recipient has already verified. Updated peers stop serving old-head operations and never fall back to external infrastructure.

## Live frames inside validated TLS

`u32be(N)||C([kind:u8,payload])` exactly, N ≤512 KiB, one reliable ordered stream, read deadline 15 seconds per frame, idle close after 60 seconds. Kinds 1 Hello, 2 challenge, 3 proof, 4 confirmation per pairing, before any sync frames. Kinds 10–14 after mutual auth and consent:

| Kind | Exact payload | Rules |
| --- | --- | --- |
| 10 inventory | `[1,head,epoch,snapshot_hash,frontier:[b32]]` | Sorted distinct ≤4096 hashes, current head only, no data until policy admission |
| 11 want | `[1, [[type:u8,hash:b32],...]]` | Sorted by tuple, ≤64 items, type registry same as files; authorized current objects/prerequisites only |
| 12 objects | `[1,[[type:u8,bytes:bstr],...]]` | ≤64 items, sorted by tuple as file, no snapshot inline, canonical and protected objects |
| 13 snapshot chunk | `[1,head,hash,total:u32,offset:u32,bytes:bstr]` | Only for signed snapshot hash, offset begins zero, contiguous nonempty chunks ≤256 KiB, exact total ≤16 MiB+256, one in flight; request by kind 11 type 7; spool encrypted bytes only and discard on disconnect |
| 14 result | `[1,head,code:u8,refs:[b32]]` | 0 committed, 1 duplicate, 2 prerequisites missing, 3 review/blocked, 4 invalid; sorted ≤64 refs; no detailed plaintext errors |

At most four concurrent handshakes, two admitted live streams, 20 accepted frames/s per stream (burst ≤10), close on sustained excess, malformed input or route/permission/current head change. Inventory frontier is the deduplicated union of current active event tips; empty if only snapshot parents. Pull missing dependencies in bounded requests, authenticate them again; no inventory reaches an unknown, unpaired or revoked peer. Exchange same-head only; if head changed or peers disagree, stop live data and verify the missing signed authority chain in an explicit file bootstrap. Acknowledgment means exact local outcome after transaction, never remote durability or global consensus. No compression, arbitrary file paths, remote RPC or plaintext operations.

### Framing example

An empty frontier inventory with head, epoch and snapshot hash consisting of 32 repeated bytes 11, 22 and 33 (hex), respectively, has payload length 107. Complete frame in hexadecimal, with each bracketed term replaced by 32 identical bytes: `0000006b 82 0a 85 01 5820 [11×32] 5820 [22×32] 5820 [33×32] 80`. This is a framing example only; the illustrative hashes do not authorize a state.
