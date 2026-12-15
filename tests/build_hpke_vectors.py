# SPDX-License-Identifier: MIT
"""Emit reproducible, public RFC 9180 test vectors to standard output."""
import hashlib
import json

from pyhpke import AEADId, CipherSuite, KDFId, KEMId


def build():
    suite = CipherSuite.new(KEMId(32), KDFId(1), AEADId(3))
    vectors = []
    for case, aad, plaintext in (
        ("message", b"Autarke public fixture AAD", b"Autarke fictional message"),
        ("empty", b"", b""),
    ):
        def ikm(role):
            return hashlib.sha256(f"Autarke L0.2 public HPKE fixture/{case}/{role}".encode()).digest()

        recipient_ikm = ikm("recipient")
        ephemeral_ikm = ikm("ephemeral")
        recipient = suite.kem.derive_key_pair(recipient_ikm)
        ephemeral = suite.kem.derive_key_pair(ephemeral_ikm)
        info = f"Autarke public HPKE interoperability/{case}".encode()
        enc, sender = suite.create_sender_context(recipient.public_key, info, eks=ephemeral)
        vectors.append({
            "case": case,
            "mode": 0,
            "kem_id": 32,
            "kdf_id": 1,
            "aead_id": 3,
            "info": info.hex(),
            "ikmR": recipient_ikm.hex(),
            "ikmE": ephemeral_ikm.hex(),
            "pkRm": recipient.public_key.to_public_bytes().hex(),
            "pkEm": ephemeral.public_key.to_public_bytes().hex(),
            "enc": enc.hex(),
            "encryption": {"aad": aad.hex(), "pt": plaintext.hex(), "ct": sender.seal(plaintext, aad).hex()},
        })
    return vectors


if __name__ == "__main__":
    print(json.dumps(build(), indent=2))
