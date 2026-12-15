"""Known answers and semantic boundary tests, using fictional data only."""
import hashlib
import hmac
import json
from pathlib import Path
import sys
import unittest
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.kdf.hkdf import HKDF

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "reference/python"))
import autarke as a


SHA256_VECTORS = json.loads((ROOT / "tests/vectors/hkdf-hmac-autarke.json").read_text())


class ReferenceTests(unittest.TestCase):
    def test_hkdf_sha256_public_vectors(self):
        for vector in SHA256_VECTORS["hkdf"]:
            with self.subTest(ikm=vector["ikm"]):
                ikm, salt, info, prk, okm = (bytes.fromhex(vector[key])
                                             for key in ("ikm", "salt", "info", "prk", "okm"))
                self.assertEqual(hmac.digest(salt, ikm, "sha256"), prk)
                self.assertEqual(HKDF(algorithm=hashes.SHA256(), length=len(okm),
                                      salt=salt, info=info).derive(ikm), okm)

    def test_hmac_sha256_public_vectors(self):
        for vector in SHA256_VECTORS["hmac"]:
            with self.subTest(message=vector["message"]):
                key, message, tag = (bytes.fromhex(vector[field]) for field in ("key", "message", "tag"))
                self.assertEqual(hmac.digest(key, message, "sha256"), tag)

    def test_bip39_known_answers(self):
        for entropy, mnemonic in [(bytes(32), "abandon "*23+"art"), (bytes([255])*32,"zoo "*23+"vote")]:
            self.assertEqual(a.encode_entropy(entropy),mnemonic)
            self.assertEqual(a.decode_mnemonic(mnemonic)[0],entropy)
        with self.assertRaisesRegex(a.ProtocolError,"invalid_mnemonic"):
            a.decode_mnemonic("abandon "*24)

    def test_all_bip39_words_roundtrip(self):
        # Every index occurs, without sharing the Rust mnemonic implementation.
        observed=set()
        for i in range(2048):
            entropy=(i << (256-11)).to_bytes(32,"big")
            mnemonic=a.encode_entropy(entropy)
            observed.add(mnemonic.split()[0])
            self.assertEqual(a.decode_mnemonic(mnemonic)[0],entropy)
        self.assertEqual(observed,set(a.WORDS))

    def test_mnemonic_separators(self):
        words=("abandon "*23+"art").upper().split()
        text=" \t\r\n"+"\t\r\n ".join(words)+"\r\n "
        self.assertEqual(a.decode_mnemonic(text)[0],bytes(32))
        for separator in ["\v","\f","\u00a0"]:
            with self.subTest(separator=repr(separator)),self.assertRaises(a.ProtocolError):
                a.decode_mnemonic(separator.join(words))

    def test_exact_framing(self):
        self.assertEqual(a.credential_prefix("a","é",1,"pin-v1").hex(),
            "0000001561757461726b652f76312f63726564656e7469616c000000016100000002c3a9000000010000000670696e2d7631")
        self.assertEqual(len(a.SALT),15)
        self.assertEqual(len(a.CONTEXT),21)
        self.assertNotEqual(a.credential_prefix("ab","c",1,"pin-v1"),a.credential_prefix("a","bc",1,"pin-v1"))

    def test_all_sampler_bytes(self):
        for profile,(length,alphabet,threshold) in a.PROFILES.items():
            counts={c:0 for c in alphabet}
            for b in range(256):
                sample=a.sample_password(profile,iter([b,0,26,52,62]+[0]*40))
                if b < threshold:
                    char=alphabet[b % len(alphabet)]
                    counts[char]+=1
                    self.assertEqual(sample["candidates"][0]["text"][0],char)
                    self.assertNotIn(0,sample["rejected_offsets"])
                else:
                    self.assertIn(0,sample["rejected_offsets"])
            self.assertEqual(set(counts.values()),{threshold//len(alphabet)})

    def test_whole_candidate_retry_preserves_position(self):
        sample=a.sample_password("standard-v1",iter([0]*24+[0,26,52,62]+[0]*20))
        self.assertEqual(sample["password"],"Aa0!"+"A"*20)
        self.assertEqual(sample["candidates"],[{"text":"A"*24,"end_offset":24,"accepted":False},
                                               {"text":"Aa0!"+"A"*20,"end_offset":48,"accepted":True}])
        self.assertEqual(a.sample_password("pin-v1",iter(range(6)))["password"],"012345")

    def test_counter_and_final_block(self):
        stream=a.HmacStream(bytes([1])*32,b"public fixture",a.MAX_U32)
        data=bytes(next(stream) for _ in range(32))
        self.assertEqual(data,hmac.digest(bytes([1])*32,b"public fixture"+b"\xff"*4,"sha256"))
        for _ in range(2):
            with self.assertRaisesRegex(a.ProtocolError,"counter_exhausted"):
                next(stream)
        stream=a.HmacStream(bytes([1])*32,b"public fixture")
        expected=hmac.digest(bytes([1])*32,b"public fixture"+bytes(4),"sha256")+hmac.digest(bytes([1])*32,b"public fixture"+b"\0\0\0\1","sha256")
        self.assertEqual(bytes(next(stream) for _ in range(64)),expected)

    def test_domain_boundaries(self):
        host=".".join(["a"*63,"b"*63,"c"*63,"d"*61])
        self.assertEqual(len(host),253)
        self.assertEqual(a.normalize_domain(host+".:65535"),host+":65535")
        for source in [host+"a","a"*64,"a..b","-a","a-","a_b","example.test..","https://x@y.test","//example.test","ftp://example.test", "example.test:0", "example.test:65536", "127.0.0.1", "http://[::1]", "exámple.test"]:
            with self.subTest(source=source),self.assertRaises(a.ProtocolError): a.normalize_domain(source)
        self.assertEqual(a.normalize_domain("HTTPS://WWW.Example.TEST.:00443/a?x=1#f"),"www.example.test:443")
        self.assertEqual(a.normalize_domain("www.www.example.test",True),"www.example.test")
        self.assertEqual(a.normalize_domain("www",True),"www")
        self.assertEqual(a.normalize_domain("example.test:"+"0"*200+"80"),"example.test:80")
        with self.assertRaises(a.ProtocolError): a.normalize_domain("www.127.0.0.1",True)

    def test_all_domain_control_bytes(self):
        for value in list(range(33))+list(range(127,256)):
            with self.subTest(value=value),self.assertRaises(a.ProtocolError):
                a.normalize_domain("example.test/path"+chr(value))
        with self.assertRaises(a.ProtocolError): a.normalize_domain("example.test/\\foo")

    def test_username_bytes_and_unicode(self):
        a.validate_username("😀"*256)
        with self.assertRaises(a.ProtocolError): a.validate_username("😀"*256+"a")
        for value in list(range(32))+list(range(0x7f,0xa0)):
            with self.subTest(value=value),self.assertRaises(a.ProtocolError): a.validate_username(chr(value))
        self.assertEqual(a.validate_username(" a "),["edge_whitespace"])
        self.assertEqual(a.validate_username("a\u200b"),["invisible_characters"])
        self.assertEqual(a.validate_username("\u00a0a"),["edge_whitespace","invisible_characters"])
        self.assertNotEqual(a.credential_prefix("a","é",1,"pin-v1"),a.credential_prefix("a","e\u0301",1,"pin-v1"))
        with self.assertRaises(a.ProtocolError): a.validate_username("\ud800")

    def test_revision_and_profile_limits(self):
        for value in [0,-1,4294967296,True,1.0,"1",None]:
            with self.subTest(value=value),self.assertRaises(a.ProtocolError): a.validate_revision(value)
        a.validate_revision(1)
        a.validate_revision(4294967295)
        for profile in ["standard","STANDARD-V1","unknown"]:
            with self.assertRaises(a.ProtocolError): a.credential_prefix("a","",1,profile)

    def test_protocol_sectors_are_separate(self):
        prk,keys=a.sector_keys(bytes(32))
        self.assertEqual(len(set(keys.values())),7)
        for name,key in keys.items():
            self.assertEqual(key,hmac.digest(prk,f"autarke/v1/{name}".encode()+b"\x01","sha256"))

    def test_request_rejection_without_echo(self):
        for raw in [b'{"domain":"a","domain":"b"}',b'{"username":"\\ud800"}',b'[]',b'{}',b'\xff',b'{"x":NaN}',b'{"protocol":"v2"}']:
            result=a.response(raw)
            self.assertFalse(result["ok"])
            self.assertNotIn("result",result)
        self.assertEqual(a.response(b" "*65537),{"ok":False,"error":"invalid_request"})


if __name__=="__main__":
    unittest.main()
