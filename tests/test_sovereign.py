"""Independent Python/Rust M5 artifact checks using publicly known fixtures."""
import ctypes
import itertools
import json
from pathlib import Path
import sys
import unittest

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'reference/python'))
import sovereign as s
from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

ROOT_WORDS='abandon '*23+'art'
OTHER_WORDS='zoo '*23+'vote'
VAULT={'schema':1,'identity_id':'00000000-0000-4000-8000-000000000001','credentials':[
    {'id':'00000000-0000-4000-8000-000000000002','title':'Example','url':'','display_username':'','notes':'public fixture',
     'favorite':True,'kind':'conventional','created_at':1,'modified_at':1,'history':[],'password':'PUBLIC-FIXTURE'}]}

class Buffer(ctypes.Structure):
    _fields_=[('data',ctypes.POINTER(ctypes.c_uint8)),('length',ctypes.c_size_t)]

lib=ctypes.CDLL(str(ROOT/'core/target/release/libautarke_core.dylib'))
lib.autarke_call.argtypes=[ctypes.c_uint32,ctypes.c_void_p,ctypes.c_size_t,ctypes.c_void_p,ctypes.c_size_t,ctypes.POINTER(Buffer)]
lib.autarke_call.restype=ctypes.c_int32
lib.autarke_buffer_free.argtypes=[Buffer]
lib.autarke_buffer_free.restype=None


def rust(operation, data=b'', key=b''):
    out=Buffer()
    status=lib.autarke_call(operation,data,len(data),key,len(key),ctypes.byref(out))
    try:
        if status:
            if out.data or out.length:
                raise AssertionError('error exposed output')
            raise ValueError(f'operation rejected ({status})')
        return ctypes.string_at(out.data,out.length)
    finally:
        lib.autarke_buffer_free(out)


class SovereignTests(unittest.TestCase):
    def setUp(self):
        self.enrollment=rust(21,ROOT_WORDS.encode())
        self.identity=self.enrollment[:160]
        self.certificate=self.enrollment[160:273]
        self.device=self.enrollment[273:]
        self.body={'created':10,'reference':'00'*16,'vault':VAULT,'ledger':None}
        self.blob=rust(22,self.enrollment[:273]+s.encoded(self.body),self.device)

    def test_rfc9180_python(self):
        vectors=json.loads((ROOT/'tests/vectors/hpke-autarke-base-x25519-chacha.json').read_text())
        self.assertEqual(len(vectors),2)
        for vector in vectors:
            with self.subTest(case=vector['case']):
                self.assertEqual([vector[key] for key in ('mode','kem_id','kdf_id','aead_id')],[0,32,1,3])
                raw=lambda name:bytes.fromhex(vector[name])
                recipient=s.SUITE.kem.derive_key_pair(raw('ikmR'))
                ephemeral=s.SUITE.kem.derive_key_pair(raw('ikmE'))
                enc,sender=s.SUITE.create_sender_context(recipient.public_key,raw('info'),eks=ephemeral)
                self.assertEqual(enc,raw('enc'))
                self.assertEqual(recipient.public_key.to_public_bytes(),raw('pkRm'))
                self.assertEqual(ephemeral.public_key.to_public_bytes(),raw('pkEm'))
                encryption=vector['encryption']
                aad,clear,ct=[bytes.fromhex(encryption[k]) for k in ('aad','pt','ct')]
                self.assertEqual(sender.seal(clear,aad),ct)
                self.assertEqual(s.SUITE.create_recipient_context(enc,recipient.private_key,raw('info')).open(ct,aad),clear)

    def test_ed25519_rfc8032(self):
        sk=bytes.fromhex('9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60')
        self.assertEqual(Ed25519PrivateKey.from_private_bytes(sk).sign(b'').hex(),'e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e065224901555fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b')

    def test_reciprocal_backup_and_identity(self):
        self.assertEqual(self.identity,s.manifest(ROOT_WORDS))
        self.assertEqual(s.open_artifact(1,self.blob,ROOT_WORDS),self.body)
        writer=s.enroll(ROOT_WORDS)
        self.assertNotEqual(writer[1][:32],self.certificate[:32])
        python=s.seal(1,self.body,*writer)
        self.assertEqual(json.loads(rust(23,python,ROOT_WORDS.encode())),self.body)
        self.assertNotEqual(rust(22,self.enrollment[:273]+s.encoded(self.body),self.device),self.blob)
        with self.assertRaises(Exception):
            s.open_artifact(1,self.blob,OTHER_WORDS)
        with self.assertRaises(ValueError):
            rust(23,self.blob,OTHER_WORDS.encode())
        for retained in [self.device, self.identity, self.certificate]:
            with self.assertRaises(ValueError):
                rust(23,self.blob,retained)

    def test_shares_bidirectional(self):
        result=rust(24,self.blob)
        size=len(result)//3
        rust_parts=[result[i:i+size] for i in range(0,len(result),size)]
        for parts in (rust_parts,s.split(self.blob)):
            for choice in (*itertools.combinations(parts,2),parts):
                self.assertEqual(s.join(choice),self.blob)
                self.assertEqual(rust(25,bytes([len(choice)])+b''.join(choice)),self.blob)
        bad=bytearray(rust_parts[2]);bad[33]^=1;bad[-32:]=s.digest(bad[:-32])
        different=s.split(self.blob)[0]
        invalid_parts=[]
        for offset in (9,26,33):
            part=bytearray(rust_parts[2])
            part[offset]^=0x40
            if offset!=33:
                part[-32:]=s.digest(part[:-32])
            invalid_parts.append([rust_parts[0],bytes(part)])
        for parts in ([rust_parts[0]], [rust_parts[0]]*2, [rust_parts[0],different], [rust_parts[0],rust_parts[1][:-1]], [*rust_parts[:2],bytes(bad)], *invalid_parts):
            with self.assertRaises(Exception):
                s.join(parts)
            with self.assertRaises(ValueError):
                rust(25,bytes([len(parts)])+b''.join(parts))

    def test_ledger_and_compaction(self):
        previous=bytes(32)
        py_writer=s.enroll(ROOT_WORDS)
        first=s.append_event(*py_writer,previous,11,'create',VAULT['credentials'][0]['id'])
        previous=s.digest(first)
        request={'previous':list(previous),'created':12,'action':'renew','record':VAULT['credentials'][0]['id']}
        second=rust(26,self.enrollment[:273]+s.encoded(request),self.device)
        self.assertEqual(s.read_event(second,ROOT_WORDS)['action'],'renew')
        self.assertEqual(json.loads(rust(27,first,ROOT_WORDS.encode()))['action'],'create')
        end=s.validate_ledger(self.identity,[first,second])
        anchor=rust(28,previous,ROOT_WORDS.encode())
        self.assertEqual(anchor,s.authorize_cut(ROOT_WORDS,previous))
        self.assertEqual(s.validate_ledger(self.identity,[second],anchor,end),end)
        for chain,expect in (([second,first],None),([first,first],None),([second],None),([first],end)):
            with self.assertRaises(Exception):
                s.validate_ledger(self.identity,chain,expected=expect)
        self.body['ledger']={'anchor':anchor.hex(),'frames':[second.hex()]}
        py_blob=s.seal(1,self.body,*py_writer)
        self.assertEqual(json.loads(rust(23,py_blob,ROOT_WORDS.encode())),self.body)
        self.assertEqual(s.open_artifact(1,rust(22,self.enrollment[:273]+s.encoded(self.body),self.device),ROOT_WORDS),self.body)

    def test_backup_ledger_anchor_conformance(self):
        device = Ed25519PrivateKey.from_private_bytes(self.device)
        record = VAULT['credentials'][0]['id']
        first = s.append_event(self.identity, self.certificate, device, bytes(32), 11, 'create', record)
        previous = s.digest(first)
        second = s.append_event(self.identity, self.certificate, device, previous, 12, 'renew', record)
        anchor = s.authorize_cut(ROOT_WORDS, previous)
        tampered = anchor[:-1] + bytes([anchor[-1] ^ 1])

        for name, ledger in (
            ('empty, omitted', {'frames': []}),
            ('empty, null', {'frames': [], 'anchor': None}),
            ('unanchored events, omitted', {'frames': [first.hex(), second.hex()]}),
            ('unanchored events, null', {'frames': [first.hex(), second.hex()], 'anchor': None}),
            ('anchored suffix', {'frames': [second.hex()], 'anchor': anchor.hex()}),
        ):
            with self.subTest(case=name):
                body = {**self.body, 'ledger': ledger}
                python_blob = s.seal(1, body, self.identity, self.certificate, device)
                rust_blob = rust(22, self.enrollment[:273] + s.encoded(body), self.device)
                self.assertEqual(json.loads(rust(23, python_blob, ROOT_WORDS.encode())), body)
                self.assertEqual(s.open_artifact(1, rust_blob, ROOT_WORDS), body)

        # Authenticate malformed payloads so readers reach the schema and continuity checks.
        public = s.SUITE.kem.deserialize_public_key(self.identity[32:64])
        def seal_for_reader(raw):
            enc, context = s.SUITE.create_sender_context(public, s.INFO[1])
            prefix = self.enrollment[:273]
            clear = prefix + device.sign(s.INFO[1] + prefix + raw) + raw
            header = s.HEADER.pack(b'AUTARK5\0', 1, 1, 0, 32, 1, 3, len(clear) + 16, enc)
            return header + context.seal(clear, header)

        def with_ledger(ledger):
            return s.encoded({**self.body, 'ledger': ledger})

        for name, raw in (
            ('malformed anchor', with_ledger({'frames': [], 'anchor': '00'})),
            ('tampered anchor', with_ledger({'frames': [second.hex()], 'anchor': tampered.hex()})),
            ('required continuity anchor omitted', with_ledger({'frames': [second.hex()]})),
            ('required continuity anchor null', with_ledger({'frames': [second.hex()], 'anchor': None})),
            ('unknown nested key', with_ledger({'frames': [], 'extra': None})),
            ('duplicate frames', with_ledger({'frames': []}).replace(b'"frames":[]', b'"frames":[],"frames":[]')),
            ('duplicate anchor', with_ledger({'frames': [], 'anchor': None}).replace(
                b'"anchor":null', b'"anchor":null,"anchor":null')),
            ('missing frames', with_ledger({'anchor': None})),
            ('missing top-level ledger', s.encoded({k: v for k, v in self.body.items() if k != 'ledger'})),
        ):
            blob = seal_for_reader(raw)
            with self.subTest(case=name):
                with self.assertRaises(ValueError):
                    rust(23, blob, ROOT_WORDS.encode())
                with self.assertRaises(InvalidSignature if name == 'tampered anchor' else ValueError):
                    s.open_artifact(1, blob, ROOT_WORDS)

    def test_operational_material_cannot_open_backup_or_history(self):
        device=Ed25519PrivateKey.from_private_bytes(self.device)
        frame=s.append_event(self.identity,self.certificate,device,bytes(32),12,'backup',None)
        operational=rust(2,ROOT_WORDS.encode())
        retained=(operational[:32],operational[32:64],self.device,
                  self.identity[:32],self.identity[32:64],self.identity[64:96])
        for kind, blob in ((1,self.blob),(2,frame[165:-64])):
            for candidate in retained:
                # Try both direct X25519 use and standard key-pair derivation.
                private_keys=(s.SUITE.kem.derive_key_pair(candidate).private_key,
                              s.SUITE.kem.deserialize_private_key(candidate))
                for private_key in private_keys:
                    receiver=s.SUITE.create_recipient_context(blob[22:54],private_key,s.INFO[kind])
                    with self.assertRaises(Exception):
                        receiver.open(blob[54:],blob[:54])

    def test_mutation_and_schemas(self):
        for index in (0,9,10,15,21,22,53,54,len(self.blob)-1):
            changed=bytearray(self.blob);changed[index]^=1
            with self.assertRaises(Exception):
                s.open_artifact(1,bytes(changed),ROOT_WORDS)
            with self.assertRaises(ValueError):
                rust(23,bytes(changed),ROOT_WORDS.encode())
        for changed in (self.blob[:-1],self.blob+b'x'):
            with self.assertRaises(ValueError):
                rust(23,changed,ROOT_WORDS.encode())
        for change in (b'{"created":1,"created":2}',s.encoded({**self.body,'unexpected':1}),s.encoded({**self.body,'created':-1})):
            with self.assertRaises(ValueError):
                rust(22,self.enrollment[:273]+change,self.device)
        for index in (40,180,220):
            bad=bytearray(self.enrollment[:273]);bad[index]^=1
            with self.assertRaises(ValueError):
                rust(22,bytes(bad)+s.encoded(self.body),self.device)

    def test_complete_portable_state_in_each_pair(self):
        import copy
        sys.path.insert(0,str(ROOT))
        from recovery.cli_core import recover
        vault=copy.deepcopy(VAULT)
        exact={'protocol':'autarke/v1','normalization':'domain-v1','original_domain':'https://www.example.test:443/login',
               'domain':'example.test:443','username':'e\u0301@example.test','revision':3,'profile':'standard-v1'}
        deterministic={**vault['credentials'][0],'id':'00000000-0000-4000-8000-000000000003',
                       'kind':'deterministic','title':'Example exact','password':None,'derivation':exact,
                       'history':[{**exact,'revision':1},{**exact,'revision':2}],'deleted_at':2,'modified_at':2}
        vault['credentials'].append(deterministic)
        writer=s.enroll(ROOT_WORDS)
        frames=[]
        for action in ['create','edit','renew','renew','trash']:
            head=s.digest(frames[-1]) if frames else bytes(32)
            frames.append(s.append_event(*writer,head,12,action,deterministic['id']))
        expected={**self.body,'vault':vault,'ledger':{'anchor':None,'frames':[frame.hex() for frame in frames]}}
        backup=rust(22,self.enrollment[:273]+s.encoded(expected),self.device)
        parts=s.split(backup)
        for pair in itertools.combinations(parts,2):
            reconstructed=rust(25,b'\x02'+b''.join(pair))
            self.assertEqual(reconstructed,backup)
            restored=s.open_artifact(1,reconstructed,ROOT_WORDS)
            self.assertEqual(restored,expected)
            self.assertEqual(json.loads(rust(23,reconstructed,ROOT_WORDS.encode())),expected)
            self.assertEqual([s.read_event(bytes.fromhex(f),ROOT_WORDS)['action'] for f in restored['ledger']['frames']],['create','edit','renew','renew','trash'])
            independent=recover({'mnemonic':ROOT_WORDS,'domain':exact['domain'],'username':exact['username'],'revision':3,'profile':exact['profile']})
            m4_keys=rust(2,ROOT_WORDS.encode())
            self.assertEqual(rust(3,s.encoded(exact),m4_keys[:32]).decode(),independent['password'])

    def test_wire_vault_size_counts_signed_whitespace(self):
        body=s.encoded(self.body)
        amount=16*1024*1024-len(s.encoded(VAULT))
        at_limit=body.replace(b'"vault":{',b'"vault":{'+b' '*amount,1)
        self.assertEqual(s.backup_vault_wire_size(at_limit),16*1024*1024)
        self.assertEqual(s.validate_body(at_limit,1,self.identity),self.body)
        excessive=at_limit.replace(b'"vault":{',b'"vault":{ ',1)
        with self.assertRaisesRegex(ValueError,'vault size'):
            s.validate_body(excessive,1,self.identity)
        with self.assertRaises(ValueError):
            rust(22,self.enrollment[:273]+excessive,self.device)

    def test_frozen_interoperable_fixture(self):
        fixture=json.loads((ROOT/'tests/vectors/sovereign-m5-v1.json').read_text())
        base=bytes.fromhex(fixture['backup'])
        restored,events=s.recover_backup(base,ROOT_WORDS)
        self.assertEqual(restored,fixture['expected'])
        self.assertEqual(len(events),len((restored['ledger'] or {}).get('frames',[])))
        self.assertEqual(json.loads(rust(23,base,ROOT_WORDS.encode())),fixture['expected'])
        parts=[bytes.fromhex(part) for part in fixture['parts']]
        for pair in itertools.combinations(parts,2):
            self.assertEqual(s.join(pair),base)
            self.assertEqual(rust(25,b'\x02'+b''.join(pair)),base)


if __name__=='__main__':
    unittest.main()
