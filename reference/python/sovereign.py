"""Independent M5 portable artifact reader and reference writer."""
import hashlib
import json
import re
import secrets
import struct

from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey
from cryptography.hazmat.primitives.kdf.hkdf import HKDF
from pyhpke import AEADId, CipherSuite, KDFId, KEMId
from shamir_mnemonic.shamir import RawShare, _interpolate

from autarke import PROFILES, decode_mnemonic, normalize_domain, validate_username

SUITE = CipherSuite.new(KEMId(32), KDFId(1), AEADId(3))
HEADER = struct.Struct('>8sHBBHHHI32s')
PART = struct.Struct('>8sH16sBBBI')
MAX_ENVELOPE = 64 * 1024 * 1024 + 70
MAX_LEDGER = 8 * 1024 * 1024
INFO = {1:b'autarke/m5/backup\0', 2:b'autarke/m5/event\0'}
MANIFEST = b'autarke/m5/manifest\0'
DEVICE = b'autarke/m5/device\0'
CHAIN = b'autarke/m5/chain\0'
CUT = b'autarke/m5/cut\0'
ACTIONS = {'create','edit','renew','trash','restore','purge','backup','policy','compact','interrupt'}


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def digest(data):
    return hashlib.sha256(data).digest()


def sector(phrase, name):
    entropy, _ = decode_mnemonic(phrase)
    return HKDF(hashes.SHA256(),32,b'autarke/v1/root',b'autarke/v1/'+name).derive(entropy)


def recipient(phrase, kind):
    return SUITE.kem.derive_key_pair(sector(phrase,{1:b'backup',2:b'history'}[kind]))


def manifest(phrase):
    authority = Ed25519PrivateKey.from_private_bytes(sector(phrase,b'authority'))
    body = authority.public_key().public_bytes_raw()
    body += recipient(phrase,1).public_key.to_public_bytes()
    body += recipient(phrase,2).public_key.to_public_bytes()
    return body + authority.sign(MANIFEST+body)


def enroll(phrase):
    identity = manifest(phrase)
    device = Ed25519PrivateKey.generate()
    certificate = device.public_key().public_bytes_raw()+secrets.token_bytes(16)+b'\x03'
    authority = Ed25519PrivateKey.from_private_bytes(sector(phrase,b'authority'))
    certificate += authority.sign(DEVICE+digest(identity)+certificate)
    return identity, certificate, device


def verify(public, signature, data):
    Ed25519PublicKey.from_public_bytes(public).verify(signature,data)


def verify_manifest(identity):
    require(len(identity)==160 and identity[32:64]!=identity[64:96], 'manifest')
    verify(identity[:32],identity[96:],MANIFEST+identity[:96])


def verify_certificate(identity, certificate):
    verify_manifest(identity)
    require(len(certificate)==113 and certificate[48]==3, 'certificate')
    verify(identity[:32],certificate[49:],DEVICE+digest(identity)+certificate[:49])


def structure(blob, kind):
    require(kind in INFO and 70<=len(blob)<=MAX_ENVELOPE, 'size')
    magic, version, tag, mode, kem, kdf, aead, size, enc = HEADER.unpack_from(blob)
    require((magic,version,tag,mode,kem,kdf,aead,size)==(b'AUTARK5\0',1,kind,0,32,1,3,len(blob)-54), 'envelope')
    return enc


def strict_json(raw):
    def pairs(fields):
        value = {}
        for name, item in fields:
            require(name not in value, 'duplicate JSON key')
            value[name] = item
        return value
    def invalid(_):
        raise ValueError('invalid JSON number')
    try:
        out = json.loads(raw.decode('utf-8'),object_pairs_hook=pairs,parse_constant=invalid,parse_float=invalid)
        # Reject escaped lone surrogates, including in otherwise ignored strings.
        json.dumps(out,ensure_ascii=False).encode('utf-8')
        return out
    except (UnicodeError, RecursionError) as error:
        raise ValueError('invalid JSON') from error


def fields(value, mandatory, optional=()):
    require(type(value) is dict and set(mandatory)<=value.keys()<=set(mandatory)|set(optional), 'schema')


def integer(value, low=0, high=2**64-1):
    require(type(value) is int and low<=value<=high, 'integer')


def bounded(value, size):
    require(type(value) is str and len(value.encode('utf-8'))<=size, 'string')


def hexadecimal(value, length=None):
    require(type(value) is str and len(value)%2==0 and (length is None or len(value)==length)
            and re.fullmatch('[0-9a-f]*',value) is not None, 'hex')
    return bytes.fromhex(value)


def uuid4(value):
    require(type(value) is str and re.fullmatch('[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}',value) is not None,'uuid4')


def parameters(value):
    fields(value, ('protocol','normalization','original_domain','domain','username','revision','profile'))
    require(value['protocol']=='autarke/v1' and value['normalization']=='domain-v1','profile version')
    bounded(value['original_domain'],65536)
    domains = [normalize_domain(value['original_domain'],False)]
    try:
        domains.append(normalize_domain(value['original_domain'],True))
    except ValueError:
        pass
    require(value['domain'] in domains,'canonical domain')
    validate_username(value['username'])
    integer(value['revision'],1,2**32-1)
    require(type(value['profile']) is str and value['profile'] in PROFILES,'profile')


def validate_vault(vault):
    fields(vault,('schema','identity_id','credentials'))
    integer(vault['schema'],1,1)
    uuid4(vault['identity_id'])
    require(type(vault['credentials']) is list and len(vault['credentials'])<=10000,'credentials')
    seen=set()
    for record in vault['credentials']:
        fields(record,('id','title','url','display_username','notes','favorite','kind','created_at','modified_at','history'),('deleted_at','derivation','password'))
        uuid4(record['id'])
        require(record['id'] not in seen,'duplicate credential')
        seen.add(record['id'])
        for name, limit in [('title',256),('url',2048),('display_username',1024),('notes',16384)]:
            bounded(record[name],limit)
        require(type(record['favorite']) is bool,'favorite')
        integer(record['created_at'])
        integer(record['modified_at'],record['created_at'])
        if record.get('deleted_at') is not None:
            integer(record['deleted_at'],record['created_at'],record['modified_at'])
        require(type(record['history']) is list and len(record['history'])<=1000,'parameter history')
        if record['kind']=='deterministic':
            require(record.get('password') is None,'deterministic password')
            parameters(record.get('derivation'))
            for previous in record['history']:
                parameters(previous)
        else:
            require(record['kind']=='conventional' and record.get('derivation') is None and not record['history'],'kind')
            password=record.get('password')
            bounded(password,4096)
            require(password and all(ord(c)>=32 and not 127<=ord(c)<=159 for c in password),'conventional password')


def encoded(value):
    return json.dumps(value,ensure_ascii=False,separators=(',',':'),allow_nan=False).encode('utf-8')


def backup_vault_wire_size(raw):
    """Measure the exact nested JSON value after strict validation of the body."""
    text=raw.decode('utf-8')
    decode=json.JSONDecoder().raw_decode
    content=re.compile(r'[^ \t\r\n]')

    def next_token(offset):
        return content.search(text,offset).start()

    offset=next_token(0)+1
    while True:
        name,end=decode(text,next_token(offset))
        start=next_token(next_token(end)+1)
        _,end=decode(text,start)
        if name=='vault':
            return len(text[start:end].encode('utf-8'))
        offset=next_token(end)+1


def validate_body(raw, kind, identity):
    body = strict_json(raw)
    if kind==1:
        fields(body,('created','reference','vault','ledger'))
        integer(body['created'])
        hexadecimal(body['reference'],32)
        validate_vault(body['vault'])
        require(backup_vault_wire_size(raw)<=16*1024*1024,'vault size')
        if body['ledger'] is not None:
            ledger=body['ledger']
            fields(ledger,('frames',),('anchor',))
            require(type(ledger['frames']) is list and len(ledger['frames'])<=4096,'ledger size')
            require(all(type(frame) is str for frame in ledger['frames']) and sum(map(len,ledger['frames']))<=2*MAX_LEDGER,'ledger size')
            anchor=ledger.get('anchor')
            validate_ledger(identity,[hexadecimal(frame) for frame in ledger['frames']],None if anchor is None else hexadecimal(anchor,192))
    else:
        fields(body,('id','previous','created','action','record'))
        hexadecimal(body['id'],32)
        hexadecimal(body['previous'],64)
        integer(body['created'])
        require(type(body['action']) is str and body['action'] in ACTIONS,'action')
        if body['record'] is not None:
            uuid4(body['record'])
    return body


def seal(kind, body, identity, certificate, device):
    raw=encoded(body)
    require(len(raw)<=MAX_ENVELOPE-407,'size')
    verify_certificate(identity,certificate)
    validate_body(raw,kind,identity)
    require(device.public_key().public_bytes_raw()==certificate[:32],'device binding')
    public=SUITE.kem.deserialize_public_key(identity[kind*32:(kind+1)*32])
    enc, context=SUITE.create_sender_context(public,INFO[kind],eks=SUITE.kem.derive_key_pair(secrets.token_bytes(32)))
    clear=identity+certificate+device.sign(INFO[kind]+identity+certificate+raw)+raw
    header=HEADER.pack(b'AUTARK5\0',1,kind,0,32,1,3,len(clear)+16,enc)
    return header+context.seal(clear,header)


def open_artifact(kind, blob, phrase, expected_certificate=None):
    enc=structure(blob,kind)
    context=SUITE.create_recipient_context(enc,recipient(phrase,kind).private_key,INFO[kind])
    clear=context.open(blob[54:],blob[:54])
    identity,certificate,signature,raw=clear[:160],clear[160:273],clear[273:337],clear[337:]
    require(identity==manifest(phrase),'identity')
    require(expected_certificate is None or certificate==expected_certificate,'event author binding')
    verify_certificate(identity,certificate)
    verify(certificate[:32],signature,INFO[kind]+identity+certificate+raw)
    return validate_body(raw,kind,identity)


def split(blob):
    structure(blob,1)
    set_id=secrets.token_bytes(16)
    random_point=secrets.token_bytes(len(blob))
    samples=[RawShare(0,blob),RawShare(1,random_point)]
    parts=[]
    for index in (1,2,3):
        data=_interpolate(samples,index)
        part=PART.pack(b'AUTKPART',1,set_id,index,3,2,len(data))+data
        parts.append(part+digest(part))
    return parts


def join(parts):
    require(2<=len(parts)<=3,'share count')
    shares, set_ids, lengths = [], set(), set()
    for part in parts:
        require(135<=len(part)<=MAX_ENVELOPE+65,'share size')
        magic,version,set_id,index,total,threshold,size=PART.unpack_from(part)
        require((magic,version,total,threshold,size)==(b'AUTKPART',1,3,2,len(part)-65) and 1<=index<=3,'share header')
        require(digest(part[:-32])==part[-32:],'share checksum')
        shares.append(RawShare(index,part[33:-32]))
        set_ids.add(set_id)
        lengths.add(size)
    require(len(set_ids)==len(lengths)==1 and len({share.x for share in shares})==len(shares),'share group')
    reconstructed=_interpolate(shares[:2],0)
    if len(shares)==3:
        require(all(_interpolate(pair,0)==reconstructed for pair in ([shares[0],shares[2]],shares[1:])),'share consistency')
    structure(reconstructed,1)
    return reconstructed


def verify_frame(identity, frame):
    require(299<=len(frame)<=MAX_LEDGER,'frame size')
    require(int.from_bytes(frame[161:165],'big')==len(frame)-229,'frame length')
    certificate=frame[48:161]
    verify_certificate(identity,certificate)
    structure(frame[165:-64],2)
    verify(certificate[:32],frame[-64:],CHAIN+frame[:-64])
    return certificate


def validate_ledger(identity, frames, anchor=None, expected=None):
    verify_manifest(identity)
    require(len(frames)<=4096 and sum(map(len,frames))<=MAX_LEDGER,'ledger size')
    previous=bytes(32)
    if anchor is not None:
        require(len(anchor)==96,'anchor')
        previous=anchor[:32]
        verify(identity[:32],anchor[32:],CUT+digest(identity)+previous)
    seen=set()
    for frame in frames:
        verify_frame(identity,frame)
        require(frame[16:48]==previous and frame[:16] not in seen,'chain')
        seen.add(frame[:16])
        previous=digest(frame)
    require(expected is None or previous==expected,'head')
    return previous


def append_event(identity,certificate,device,previous,created,action,record=None):
    identifier=secrets.token_bytes(16)
    envelope=seal(2,{'id':identifier.hex(),'previous':previous.hex(),'created':created,'action':action,'record':record},identity,certificate,device)
    frame=identifier+previous+certificate+struct.pack('>I',len(envelope))+envelope
    return frame+device.sign(CHAIN+frame)


def read_event(frame,phrase):
    certificate=verify_frame(manifest(phrase),frame)
    event=open_artifact(2,frame[165:-64],phrase,certificate)
    require(event['id']==frame[:16].hex() and event['previous']==frame[16:48].hex(),'event binding')
    return event


def recover_backup(blob,phrase):
    """Authenticate and validate the vault and all included historical event content."""
    body=open_artifact(1,blob,phrase)
    ledger=body['ledger']
    frames=[] if ledger is None else ledger['frames']
    return body,[read_event(bytes.fromhex(frame),phrase) for frame in frames]


def authorize_cut(phrase,previous):
    require(len(previous)==32,'head')
    authority=Ed25519PrivateKey.from_private_bytes(sector(phrase,b'authority'))
    return previous+authority.sign(CUT+digest(manifest(phrase))+previous)
