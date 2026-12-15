"""Traceless recovery path, separate from the public-vector adapters."""
import hashlib
import hmac
import sys
from pathlib import Path
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.kdf.hkdf import HKDF

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "reference/python"))
from autarke import (ProtocolError, PROFILES, normalize_domain, validate_username,
                     validate_revision, decode_mnemonic, credential_prefix)


def recover(request):
    """Return only password and recovery metadata; never build a trace."""
    if not isinstance(request, dict) or set(request) - {"mnemonic", "domain", "username", "revision", "profile", "strip_www", "protocol"}:
        raise ProtocolError("invalid_request")
    if request.get("protocol", "autarke/v1") != "autarke/v1":
        raise ProtocolError("invalid_request")
    domain = normalize_domain(request.get("domain"), request.get("strip_www", False))
    username = request.get("username")
    warnings = validate_username(username)
    revision = request.get("revision", 1)
    validate_revision(revision)
    profile = request.get("profile", "standard-v1")
    if not isinstance(profile, str) or profile not in PROFILES:
        raise ProtocolError("invalid_profile")
    entropy = key = block = None
    try:
        decoded, _ = decode_mnemonic(request.get("mnemonic"))
        entropy = bytearray(decoded)
        decoded = None
        key = HKDF(algorithm=hashes.SHA256(), length=32, salt=b"autarke/v1/root",
                   info=b"autarke/v1/password").derive(entropy)
        entropy[:] = bytes(32)
        prefix = credential_prefix(domain, username, revision, profile)
        length, alphabet, threshold = PROFILES[profile]
        counter = 0
        block = bytearray()
        offset = 0
        candidate = ""
        while True:
            if offset == len(block):
                if counter > 0xFFFFFFFF:
                    raise ProtocolError("counter_exhausted")
                block[:] = bytes(len(block))
                block = bytearray(hmac.digest(key, prefix + counter.to_bytes(4, "big"), hashlib.sha256))
                counter += 1
                offset = 0
            value = block[offset]
            offset += 1
            if value >= threshold:
                continue
            candidate += alphabet[value % len(alphabet)]
            if len(candidate) == length:
                valid = profile == "pin-v1" or (
                    any("A" <= c <= "Z" for c in candidate)
                    and any("a" <= c <= "z" for c in candidate)
                    and any("0" <= c <= "9" for c in candidate)
                    and (profile == "compatible-v1" or any(c in "!@#$%&*+-_" for c in candidate)))
                if valid:
                    return {"protocol": "autarke/v1", "normalization": "domain-v1", "domain": domain,
                            "username": username, "revision": revision, "profile": profile,
                            "warnings": warnings, "password": candidate}
                candidate = ""
    finally:
        if entropy is not None:
            entropy[:] = bytes(len(entropy))
        if block is not None:
            block[:] = bytes(len(block))
        key = None
