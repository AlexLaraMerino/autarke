"""Experimental offline Autarke v1 reference. Public test data only."""
from __future__ import annotations

import hashlib
import hmac
import json
from pathlib import Path
import sys
import unicodedata

from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.kdf.hkdf import HKDF

SALT = b"autarke/v1/root"
CONTEXT = b"autarke/v1/credential"
SECTORS = ("password", "vault", "sync", "discovery", "authority", "backup", "history")
FULL = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%&*+-_"
ALPHANUMERIC = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
PROFILES = {
    "standard-v1": (24, FULL, 216),
    "extended-v1": (32, FULL, 216),
    "compatible-v1": (16, ALPHANUMERIC, 248),
    "pin-v1": (6, "0123456789", 250),
}
MAX_U32 = 0xFFFFFFFF
MAX_LINE = 65536
WORDLIST = (Path(__file__).with_name("english.txt")).read_bytes()
if hashlib.sha256(WORDLIST).hexdigest() != "2f5eed53a4727b4bf8880d8f3f199efc90e58503646d9ff8eff3a2ed3b24dbda":
    raise RuntimeError("BIP39 wordlist checksum mismatch")
WORDS = WORDLIST.decode("ascii").splitlines()
WORD_INDEX = {word: i for i, word in enumerate(WORDS)}
WHITE_SPACE = set(range(9, 14)) | {32, 0x85, 0xA0, 0x1680, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000} | set(range(0x2000, 0x200B))


class ProtocolError(ValueError):
    """An input-independent error class, safe to return without echoing input."""


def fail(code):
    raise ProtocolError(code)


def decimal_value(text, maximum):
    if not text or any(c < "0" or c > "9" for c in text):
        return None
    significant = text.lstrip("0") or "0"
    bound = str(maximum)
    if (len(significant), significant) > (len(bound), bound):
        return None
    return int(significant)


def normalize_domain(source, strip_www=False):
    if not isinstance(source, str) or type(strip_www) is not bool:
        fail("invalid_domain")
    if not source or any(not 0x21 <= ord(c) <= 0x7E or c == "\\" for c in source):
        fail("invalid_domain")
    rest = source
    for scheme in ("http://", "https://"):
        if rest[:len(scheme)].lower() == scheme:
            rest = rest[len(scheme):]
            break
    end = min((rest.find(c) for c in "/?#" if c in rest), default=len(rest))
    authority = rest[:end]
    if not authority or any(c in authority for c in "@[]") or authority.count(":") > 1:
        fail("invalid_domain")
    hostname, colon, port = authority.partition(":")
    suffix = ""
    if colon:
        value = decimal_value(port, 65535)
        if value is None or value == 0:
            fail("invalid_domain")
        suffix = ":" + str(value)
    if hostname.endswith("."):
        hostname = hostname[:-1]
    hostname = hostname.lower()
    if not 1 <= len(hostname) <= 253:
        fail("invalid_domain")
    labels = hostname.split(".")
    for label in labels:
        if not 1 <= len(label) <= 63 or label[0] == "-" or label[-1] == "-":
            fail("invalid_domain")
        if any(not ("a" <= c <= "z" or "0" <= c <= "9" or c == "-") for c in label):
            fail("invalid_domain")
    if len(labels) == 4 and all(decimal_value(label, 255) is not None for label in labels):
        fail("invalid_domain")
    if strip_www and hostname.startswith("www."):
        hostname = hostname[4:]
    if not hostname:
        fail("invalid_domain")
    selected_labels = hostname.split(".")
    if len(selected_labels) == 4 and all(decimal_value(label, 255) is not None for label in selected_labels):
        fail("invalid_domain")
    return hostname + suffix


def validate_username(username):
    if not isinstance(username, str):
        fail("invalid_username")
    try:
        encoded = username.encode("utf-8", errors="strict")
    except UnicodeError:
        fail("invalid_username")
    if len(encoded) > 1024 or any(ord(c) < 32 or 0x7F <= ord(c) <= 0x9F for c in username):
        fail("invalid_username")
    warnings = []
    if username and (ord(username[0]) in WHITE_SPACE or ord(username[-1]) in WHITE_SPACE):
        warnings.append("edge_whitespace")
    if any(unicodedata.category(c) == "Cf" or (ord(c) in WHITE_SPACE and c != " ") for c in username):
        warnings.append("invisible_characters")
    return warnings


def decode_mnemonic(text):
    if not isinstance(text, str) or any(not ("a" <= c <= "z" or "A" <= c <= "Z" or c in " \t\r\n") for c in text):
        fail("invalid_mnemonic")
    words = text.lower().split()
    if len(words) != 24 or any(word not in WORD_INDEX for word in words):
        fail("invalid_mnemonic")
    bits = 0
    for word in words:
        bits = (bits << 11) | WORD_INDEX[word]
    entropy = (bits >> 8).to_bytes(32, "big")
    if (bits & 255) != hashlib.sha256(entropy).digest()[0]:
        fail("invalid_mnemonic")
    return entropy, " ".join(words)


def encode_entropy(entropy):
    if not isinstance(entropy, bytes) or len(entropy) != 32:
        fail("invalid_entropy")
    bits = (int.from_bytes(entropy, "big") << 8) | hashlib.sha256(entropy).digest()[0]
    return " ".join(WORDS[(bits >> shift) & 2047] for shift in range(253, -1, -11))


def sector_keys(entropy):
    if len(entropy) != 32:
        fail("invalid_entropy")
    keys = {name: HKDF(algorithm=hashes.SHA256(), length=32, salt=SALT,
                       info=f"autarke/v1/{name}".encode("ascii")).derive(entropy)
            for name in SECTORS}
    # Exposed solely for public-vector comparison; HKDF itself uses the library.
    prk = hmac.digest(SALT, entropy, "sha256")
    return prk, keys


def validate_revision(revision):
    if type(revision) is not int or not 1 <= revision <= MAX_U32:
        fail("invalid_revision")


def credential_prefix(domain, username, revision, profile):
    if normalize_domain(domain) != domain:
        fail("invalid_domain")
    validate_username(username)
    validate_revision(revision)
    if profile not in PROFILES:
        fail("invalid_profile")
    def lp(value):
        return len(value).to_bytes(4, "big") + value
    return (lp(CONTEXT) + lp(domain.encode("utf-8")) + lp(username.encode("utf-8"))
            + revision.to_bytes(4, "big") + lp(profile.encode("ascii")))


class HmacStream:
    def __init__(self, key, prefix, start_counter=0):
        if len(key) != 32 or type(start_counter) is not int or not 0 <= start_counter <= MAX_U32:
            fail("invalid_request")
        self.key = key
        self.prefix = prefix
        self.next_counter = start_counter
        self.block = b""
        self.position = 0
        self.blocks = []

    def __iter__(self):
        return self

    def __next__(self):
        if self.position == len(self.block):
            if self.next_counter > MAX_U32:
                fail("counter_exhausted")
            counter = self.next_counter
            message = self.prefix + counter.to_bytes(4, "big")
            self.block = hmac.digest(self.key, message, "sha256")
            self.blocks.append({"counter": counter, "message_hex": message.hex(), "hmac_hex": self.block.hex()})
            self.next_counter += 1
            self.position = 0
        result = self.block[self.position]
        self.position += 1
        return result


def sample_password(profile, stream):
    if profile not in PROFILES:
        fail("invalid_profile")
    length, alphabet, threshold = PROFILES[profile]
    candidate = ""
    candidates, rejected = [], []
    consumed = 0
    for value in stream:
        offset = consumed
        consumed += 1
        if value >= threshold:
            rejected.append(offset)
            continue
        candidate += alphabet[value % len(alphabet)]
        if len(candidate) == length:
            valid = profile == "pin-v1" or (
                any("A" <= c <= "Z" for c in candidate)
                and any("a" <= c <= "z" for c in candidate)
                and any("0" <= c <= "9" for c in candidate)
                and (profile == "compatible-v1" or any(c in "!@#$%&*+-_" for c in candidate)))
            candidates.append({"text": candidate, "end_offset": consumed, "accepted": valid})
            if valid:
                return {"password": candidate, "consumed_bytes": consumed,
                        "rejected_offsets": rejected, "candidates": candidates}
            candidate = ""
    fail("counter_exhausted")


def handle(request):
    if not isinstance(request, dict):
        fail("invalid_request")
    operation = request.get("operation", "derive")
    allowed = {
        "derive": {"operation", "protocol", "domain", "username", "revision", "profile", "strip_www", "mnemonic"},
        "normalize": {"operation", "protocol", "domain", "strip_www"},
        "decode": {"operation", "protocol", "mnemonic"},
        "from_entropy": {"operation", "protocol", "entropy_hex"},
    }
    if not isinstance(operation, str) or operation not in allowed or set(request) - allowed[operation]:
        fail("invalid_request")
    if request.get("protocol", "autarke/v1") != "autarke/v1":
        fail("invalid_request")
    if operation == "from_entropy":
        text = request.get("entropy_hex")
        if not isinstance(text, str) or len(text) != 64 or any(c not in "0123456789abcdefABCDEF" for c in text):
            fail("invalid_entropy")
        entropy = bytes.fromhex(text)
        return {"entropy_hex": entropy.hex(), "mnemonic": encode_entropy(entropy)}
    if operation == "decode":
        entropy, mnemonic = decode_mnemonic(request.get("mnemonic"))
        return {"entropy_hex": entropy.hex(), "mnemonic": mnemonic}
    domain = normalize_domain(request.get("domain"), request.get("strip_www", False))
    if operation == "normalize":
        return {"domain": domain}
    username = request.get("username")
    warnings = validate_username(username)
    revision = request.get("revision", 1)
    validate_revision(revision)
    profile = request.get("profile", "standard-v1")
    if not isinstance(profile, str) or profile not in PROFILES:
        fail("invalid_profile")
    entropy, mnemonic = decode_mnemonic(request.get("mnemonic"))
    prk, keys = sector_keys(entropy)
    prefix = credential_prefix(domain, username, revision, profile)
    stream = HmacStream(keys["password"], prefix)
    result = sample_password(profile, stream)
    return {"protocol": "autarke/v1", "normalization": "domain-v1", "domain": domain,
            "username": username, "revision": revision, "profile": profile, "warnings": warnings,
            "entropy_hex": entropy.hex(), "mnemonic": mnemonic, "prk_hex": prk.hex(),
            "sector_keys_hex": {name: key.hex() for name, key in keys.items()},
            "prefix_hex": prefix.hex(), "blocks": stream.blocks, **result}


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            fail("invalid_request")
        result[key] = value
    return result


def response(raw):
    try:
        if len(raw) > MAX_LINE:
            fail("invalid_request")
        request = json.loads(raw.decode("utf-8", "strict"), object_pairs_hook=unique_object,
                             parse_constant=lambda _: fail("invalid_request"))
        def validate_scalars(value):
            if isinstance(value, str):
                value.encode("utf-8", "strict")
            elif isinstance(value, dict):
                for key, child in value.items():
                    validate_scalars(key)
                    validate_scalars(child)
            elif isinstance(value, list):
                for child in value:
                    validate_scalars(child)
        validate_scalars(request)
        return {"ok": True, "result": handle(request)}
    except ProtocolError as error:
        return {"ok": False, "error": str(error)}
    except (UnicodeError, ValueError, TypeError, RecursionError):
        return {"ok": False, "error": "invalid_request"}


def main():
    if sys.argv[1:] != ["--public-test-vectors"]:
        print("Experimental test harness: requires --public-test-vectors; fictional data only.", file=sys.stderr)
        return 2
    while True:
        raw = sys.stdin.buffer.readline(MAX_LINE + 1)
        if not raw:
            break
        oversized = len(raw) > MAX_LINE
        if oversized and not raw.endswith(b"\n"):
            while tail := sys.stdin.buffer.readline(MAX_LINE + 1):
                if tail.endswith(b"\n"):
                    break
        answer = {"ok": False, "error": "invalid_request"} if oversized else response(raw)
        print(json.dumps(answer, ensure_ascii=True, separators=(",", ":")), flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
