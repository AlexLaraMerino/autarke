"""Read-only cross-language tests against fixed fictional vectors and edge cases."""
import argparse
import errno
import hashlib
import json
from pathlib import Path
import socket
import subprocess
import sys

CASES = 0
ROOT = Path(__file__).resolve().parents[1]
PYTHON = [sys.executable, str(ROOT / "reference/python/autarke.py"), "--public-test-vectors"]
RUST = [str(ROOT / "core/target/debug/autarke-core"), "--public-test-vectors"]


def run(command, requests):
    payload = b"".join((item if isinstance(item,bytes) else json.dumps(item,ensure_ascii=True).encode("ascii"))+b"\n" for item in requests)
    process = subprocess.run(command, input=payload, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=60, check=True)
    if process.stderr:
        raise AssertionError(f"Unexpected stderr from {command[0]}")
    lines=process.stdout.splitlines()
    if len(lines)!=len(requests):
        raise AssertionError(f"Expected {len(requests)} responses, got {len(lines)}")
    return [json.loads(line) for line in lines]


def compare(requests, expected=None):
    global CASES
    CASES += len(requests)
    python, rust = run(PYTHON,requests),run(RUST,requests)
    for i,(left,right) in enumerate(zip(python,rust)):
        if left!=right:
            # Never print root material or a whole request in failure diagnostics.
            raise AssertionError(f"Cross-language mismatch at case {i}")
        if expected is not None and left!=expected[i]:
            raise AssertionError(f"Known expectation mismatch at case {i}")
    return python


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--require-network-denied",action="store_true")
    args=parser.parse_args()
    if args.require_network_denied:
        try:
            socket.create_connection(("127.0.0.1",9),timeout=1)
        except OSError as error:
            if error.errno not in (errno.EPERM,errno.EACCES):
                raise AssertionError("Network probe failed without proving OS network denial") from error
        else:
            raise AssertionError("Network access was not denied")
        print("OS network-denial probe: PASS (EPERM/EACCES)")
    fixtures=json.loads((ROOT/"tests/vectors/derivation-v1.json").read_text())["vectors"]
    compare([v["request"] for v in fixtures],[v["expected"] for v in fixtures])
    print(f"Frozen public vectors with all intermediate results: {len(fixtures)} PASS")
    mnemonic="abandon "*23+"art"
    base={"mnemonic":mnemonic,"domain":"example.test","username":"public-user"}
    positive=[("HTTP://EXAMPLE.TEST/a?b#c",False,"example.test"),
              ("example.test:00080",False,"example.test:80"),
              ("https://example.test:00443",False,"example.test:443"),
              ("example.test.",False,"example.test"),
              ("www.example.test",True,"example.test"),
              ("www.www.example.test",True,"www.example.test"),
              ("www",True,"www"),("localhost",False,"localhost"),
              ("123",False,"123"),("xn--bcher-kva.example",False,"xn--bcher-kva.example"),
              ("a-b.example.test:65535",False,"a-b.example.test:65535"),
              ("example.test/path@name?url=https://other.test",False,"example.test"),
              ("example.test:"+"0"*200+"1",False,"example.test:1"),
              ("256.0.0.1",False,"256.0.0.1")]
    host=".".join(["a"*63,"b"*63,"c"*63,"d"*61])
    positive.append((host+".:65535",False,host+":65535"))
    requests=[{"operation":"normalize","domain":source,"strip_www":strip} for source,strip,_ in positive]
    compare(requests,[{"ok":True,"result":{"domain":expected}} for _,_,expected in positive])
    canonical=[expected for _,_,expected in positive]
    compare([{"operation":"normalize","domain":name} for name in canonical],
            [{"ok":True,"result":{"domain":name}} for name in canonical])
    print(f"Normalization known answers and idempotence: {len(positive)*2} PASS")
    invalid_domains=["", " example.test","example.test ","https://user:pass@example.test","https://@example.test",
        "//example.test","ftp://example.test","mailto:alice@example.test","http:/example.test","https://",
        "example..test",".example.test","example.test..","-a.test","a-.test","a_b.test","a"*64+".test",host+"a",
        "example.test:","example.test:0","example.test:00000","example.test:65536","example.test:-1","example.test:+80",
        "example.test:1.0","example.test:80:90","example.test:"+"9"*100,
        "127.0.0.1","001.002.003.004","http://[::1]","::1","[::1]:80",
        "éxample.test","example.test/é","example%2etest","example.test/\\foo","example.test\u00a0"]
    invalid_domains += ["example.test/path"+chr(i) for i in list(range(33))+list(range(127,160))]
    bad=[({"operation":"normalize","domain":d},"invalid_domain") for d in invalid_domains]
    bad.append(({"operation":"normalize","domain":"www.127.0.0.1","strip_www":True},"invalid_domain"))
    for value in [0,-1,4294967296,True,1.0,"1",None]: bad.append(({**base,"revision":value},"invalid_revision"))
    for value in ["standard","STANDARD-V1","",None,12]: bad.append(({**base,"profile":value},"invalid_profile"))
    for value in [None,False,"😀"*256+"a"]: bad.append(({**base,"username":value},"invalid_username"))
    for i in list(range(32))+list(range(127,160)): bad.append(({**base,"username":"a"+chr(i)},"invalid_username"))
    for text in ["abandon "*24,"abandon "*23,"abandon "*25,"abandon "*23+"unknownword",
                 "abandon\u00a0"*23+"art","abandon\v"*23+"art","abandon\f"*23+"art","ábándon "*23+"art"]:
        bad.append(({**base,"mnemonic":text},"invalid_mnemonic"))
    bad += [({**base,"passphrase":""},"invalid_request"),({**base,"protocol":"autarke/v2"},"invalid_request"),
            ({"operation":"unknown"},"invalid_request"),({"operation":[]},"invalid_request"),
            ({"operation":"from_entropy","entropy_hex":"0"*63},"invalid_entropy"),
            ({"operation":"from_entropy","entropy_hex":"z"*64},"invalid_entropy"),
            ({"operation":"normalize","domain":"a","strip_www":"false"},"invalid_domain")]
    compare([request for request,_ in bad],[{"ok":False,"error":code} for _,code in bad])
    malformed=[b'[]',b'{}{}',b'{',b'{"domain":"a","domain":"b"}',b'{"x":NaN}',
               b'{"username":"\\ud800"}',b'{"domain":"\\udfff"}',b'{"mnemonic":"\xff"}',b' '*200000,b'{}']
    compare(malformed,[{"ok":False,"error":"invalid_request"} for _ in malformed[:-1]] + [{"ok":False,"error":"invalid_domain"}])
    print(f"Invalid inputs and adapter limits: {len(bad)+len(malformed)} PASS")
    # Cover every BIP39 first-word index and validate independent decoders.
    entropies=[(i << 245).to_bytes(32,"big").hex() for i in range(2048)]
    encoded=compare([{"operation":"from_entropy","entropy_hex":e} for e in entropies])
    decoded=compare([{"operation":"decode","mnemonic":r["result"]["mnemonic"]} for r in encoded])
    for expected,result in zip(entropies,decoded):
        assert result["result"]["entropy_hex"]==expected
    upper="\t\r\n "+" \t\r\n".join(mnemonic.upper().split())+"\n"
    compare([{"operation":"decode","mnemonic":upper}], [{"ok":True,"result":{"entropy_hex":"00"*32,"mnemonic":mnemonic}}])
    print("Independent BIP39 encoding/decoding and ASCII separator handling: 4097 PASS")
    # Deterministic corpus, not production identity generation or random secrets.
    corpus=[]
    corpus_entropy=[hashlib.sha256(f"autarke PUBLIC FICTIONAL M2 {i}".encode()).hexdigest() for i in range(256)]
    corpus_mnemonics=compare([{"operation":"from_entropy","entropy_hex":e} for e in corpus_entropy])
    for i in range(256):
        encoded=corpus_mnemonics[i]["result"]["mnemonic"]
        corpus.append({"mnemonic":encoded,"domain":f"https://www.service-{i}.example.test:{1+i}/a?b#c",
            "username":["", "Alice", " alice ", "é", "e\u0301", "a\u200bb", "😀"*256, "\u00a0a"][i%8],
            "revision":[1,2,4294967295][i%3],"profile":list(("standard-v1","extended-v1","compatible-v1","pin-v1"))[i%4],
            "strip_www":bool(i%2)})
    results=compare(corpus)
    assert all(r["ok"] for r in results)
    print("Deterministic fictional cross-language corpus, all profiles and traces: 256 PASS")
    for command in [PYTHON[:-1],RUST[:-1]]:
        proc=subprocess.run(command,input=b"",stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=10)
        assert proc.returncode==2 and not proc.stdout
    print("Explicit public-test flag required by both harnesses: PASS")
    print(f"Interoperability and negative-input suite: PASS ({CASES} cases per implementation)")


if __name__=="__main__":
    main()
