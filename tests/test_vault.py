"""M4 production C ABI / independent AES-GCM oracle. Fictional data only."""
import ctypes
import json
from pathlib import Path
import unittest
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.hkdf import HKDF

ROOT=Path(__file__).resolve().parents[1]
class Buffer(ctypes.Structure):
    _fields_=[('data',ctypes.POINTER(ctypes.c_uint8)),('length',ctypes.c_size_t)]
LIB=ctypes.CDLL(str(ROOT/'core/target/release/libautarke_core.dylib'))
LIB.autarke_call.argtypes=[ctypes.c_uint32,ctypes.c_void_p,ctypes.c_size_t,ctypes.c_void_p,ctypes.c_size_t,ctypes.POINTER(Buffer)]
LIB.autarke_call.restype=ctypes.c_int32
LIB.autarke_buffer_free.argtypes=[Buffer]
LIB.autarke_buffer_free.restype=None

def call(operation,data=b'',key=b''):
    output=Buffer()
    status=LIB.autarke_call(operation,data,len(data),key,len(key),ctypes.byref(output))
    try:
        if status:raise ValueError(status)
        return ctypes.string_at(output.data,output.length)
    finally:LIB.autarke_buffer_free(output)

def json_bytes(value):return json.dumps(value,ensure_ascii=False,separators=(',',':')).encode()
def subkey(key,salt):return HKDF(algorithm=hashes.SHA256(),length=32,salt=salt,info=b'autarke/v1/vault-file').derive(key)
STATE={'schema':1,'identity_id':'00000000-0000-4000-8000-000000000001','credentials':[]}

class VaultTests(unittest.TestCase):
    def test_independent_python_decryption_of_native_file(self):
        key=bytes([0x11])*32;plain=json_bytes(STATE);blob=call(4,plain,key)
        self.assertEqual(blob[:8],b'AUTARKE\0');self.assertEqual(blob[8:12],b'\0\1\0\1')
        self.assertEqual(int.from_bytes(blob[12:16],'big'),len(plain));self.assertEqual(len(blob),len(plain)+76)
        decoded=AESGCM(subkey(key,blob[16:48])).decrypt(blob[48:60],blob[60:],blob[:60])
        self.assertEqual(decoded,plain)
    def test_native_decryption_of_independent_python_file(self):
        plain=json_bytes(STATE);key=bytes([0x22])*32;salt=bytes(range(32));nonce=bytes(range(12))
        header=b'AUTARKE\0'+b'\0\1\0\1'+len(plain).to_bytes(4,'big')+salt+nonce
        blob=header+AESGCM(subkey(key,salt)).encrypt(nonce,plain,header)
        self.assertEqual(call(5,blob,key),plain)
    def test_native_abi_all_27_vectors_and_two_sectors_only(self):
        for vector in json.loads((ROOT/'tests/vectors/derivation-v1.json').read_text())['vectors']:
            r=vector['expected']['result'];keys=call(2,r['mnemonic'].encode())
            self.assertEqual(len(keys),64);self.assertEqual(keys[:32].hex(),r['sector_keys_hex']['password']);self.assertEqual(keys[32:].hex(),r['sector_keys_hex']['vault'])
            parameters={'protocol':'autarke/v1','normalization':'domain-v1','original_domain':r['domain'],'domain':r['domain'],'username':r['username'],'revision':r['revision'],'profile':r['profile']}
            self.assertEqual(call(3,json_bytes(parameters),keys[:32]).decode(),r['password'])
    def test_corruption_limits_and_no_partial_output(self):
        key=bytes(32);blob=call(4,json_bytes(STATE),key)
        for index in range(len(blob)):
            damaged=bytearray(blob);damaged[index]^=1
            with self.assertRaises(ValueError):call(5,bytes(damaged),key)
        for length in range(len(blob)):
            with self.assertRaises(ValueError):call(5,blob[:length],key)
        for data in [blob+b'0',b'0'*(16*1024*1024+77)]:
            with self.assertRaises(ValueError):call(5,data,key)
        with self.assertRaises(ValueError):call(5,blob,bytes([1])*32)
        with self.assertRaises(ValueError):call(4,b'{}',key)
    def test_authenticated_but_ambiguous_or_incompatible_json(self):
        key=bytes(32);salt=bytes(range(32));nonce=bytes(12)
        invalid=[b'{"schema":1,"schema":1,"identity_id":"00000000-0000-4000-8000-000000000001","credentials":[]}',json_bytes({**STATE,'unknown':1}),json_bytes({**STATE,'schema':2})]
        for plain in invalid:
            header=b'AUTARKE\0'+b'\0\1\0\1'+len(plain).to_bytes(4,'big')+salt+nonce
            encrypted=header+AESGCM(subkey(key,salt)).encrypt(nonce,plain,header)
            with self.assertRaises(ValueError):call(5,encrypted,key)
    def test_generator_all_group_masks_and_bounds(self):
        groups=['ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz','0123456789','!@#$%&*+-_']
        for mask in range(1,16):
            for length in [8,24,128]:
                value=call(6,json_bytes({'length':length,'groups':mask})).decode()
                self.assertEqual(len(value),length)
                for i,alphabet in enumerate(groups):self.assertEqual(any(c in alphabet for c in value),bool(mask&(1<<i)))
        for request in [{'length':7,'groups':15},{'length':129,'groups':15},{'length':24,'groups':0},{'length':24,'groups':16}]:
            with self.assertRaises(ValueError):call(6,json_bytes(request))
    def test_abi_rejects_bad_operation_and_null_inputs(self):
        output=Buffer()
        self.assertEqual(LIB.autarke_call(99,None,0,None,0,ctypes.byref(output)),1)
        self.assertFalse(output.data);self.assertEqual(output.length,0)
        self.assertEqual(LIB.autarke_call(2,None,32,None,0,ctypes.byref(output)),1)
        self.assertEqual(LIB.autarke_call(2,None,0,None,0,None),1)
        LIB.autarke_buffer_free(Buffer())

if __name__=='__main__':unittest.main()
