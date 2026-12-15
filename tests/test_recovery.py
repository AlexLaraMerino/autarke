"""M3 recovery: only public fictional secrets; no trace adapter is invoked."""
import base64
import hashlib
from html.parser import HTMLParser
import errno
import json
import os
from pathlib import Path
import pty
import select
import signal
import subprocess
import sys
import time
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
from recovery.cli_core import recover, ProtocolError
from recovery_cli import TEXT

FIXTURES=json.loads((ROOT/'tests/vectors/derivation-v1.json').read_text())['vectors']
FIELDS=('protocol','normalization','domain','username','revision','profile','warnings','password')


def terminal_session(language='en', reveal=True, invalid_seed=False):
    text=TEXT[language]
    vector=FIXTURES[0]
    child,fd=pty.fork()
    if child==0:
        os.execv(sys.executable,[sys.executable,str(ROOT/'recovery_cli.py'),'--lang',language])
    transcript=b''
    try:
        def expect(fragment):
            nonlocal transcript
            target=fragment.encode()
            deadline=time.monotonic()+15
            while target not in transcript:
                if time.monotonic()>deadline: raise AssertionError('Terminal prompt timeout')
                if select.select([fd],[],[],0.1)[0]:
                    try: data=os.read(fd,4096)
                    except OSError as error:
                        if error.errno==errno.EIO: raise AssertionError('Terminal exited before prompt') from None
                        raise
                    if not data: raise AssertionError('Terminal closed before prompt')
                    transcript+=data
        def reply(key,value):
            expect(text[key]);os.write(fd,value.encode()+b'\n')
        reply('domain',vector['request']['domain'])
        reply('www','')
        reply('username','hidden-public-username')
        reply('revision','1')
        reply('profile','1')
        reply('seed','abandon '*24 if invalid_seed else vector['request']['mnemonic'])
        if not invalid_seed:
            expect(text['show'])
            # Neither mnemonic nor username may echo before explicit reveal.
            if vector['request']['mnemonic'].encode() in transcript or b'hidden-public-username' in transcript:
                raise AssertionError('Sensitive terminal input echoed')
            os.write(fd,(text['word'] if reveal else '').encode()+b'\n')
        deadline=time.monotonic()+15
        code=None
        while time.monotonic()<deadline:
            if select.select([fd],[],[],0.1)[0]:
                try:
                    data=os.read(fd,4096)
                    if data: transcript+=data
                except OSError as error:
                    if error.errno!=errno.EIO: raise
            done,status=os.waitpid(child,os.WNOHANG)
            if done:
                code=os.waitstatus_to_exitcode(status);break
        if code is None: raise AssertionError('Terminal exit timeout')
        return code,transcript.decode('utf-8',errors='replace')
    finally:
        os.close(fd)
        try: os.kill(child,signal.SIGTERM)
        except ProcessLookupError: pass
        try: os.waitpid(child,0)
        except ChildProcessError: pass


class RecoveryTests(unittest.TestCase):
    def test_self_contained_bundle_and_csp(self):
        class Document(HTMLParser):
            def __init__(self):
                super().__init__();self.csp=None;self.scripts=[];self.styles=[];self.current=None;self.references=[]
            def handle_starttag(self,tag,attributes):
                attrs=dict(attributes)
                if tag=='meta' and attrs.get('http-equiv')=='Content-Security-Policy': self.csp=attrs['content']
                for name in ('src','href','action'):
                    if name in attrs: self.references.append((tag,name))
                if tag in ('script','style'):
                    self.current=tag
                    (self.scripts if tag=='script' else self.styles).append('')
            def handle_endtag(self,tag):
                if tag==self.current:self.current=None
            def handle_data(self,data):
                if self.current=='script':self.scripts[-1]+=data
                if self.current=='style':self.styles[-1]+=data
        document=Document();document.feed((ROOT/'recovery.html').read_text())
        self.assertEqual(document.references,[])
        self.assertEqual(len(document.scripts),1);self.assertEqual(len(document.styles),1)
        for block in document.scripts+document.styles:
            digest=base64.b64encode(hashlib.sha256(block.encode()).digest()).decode()
            self.assertIn("'sha256-"+digest+"'",document.csp)
        for directive in ('default-src','connect-src','object-src','base-uri','form-action','frame-src','worker-src'):
            self.assertIn(directive+" 'none'",document.csp)
        self.assertNotIn("'unsafe-inline'",document.csp);self.assertNotIn("'unsafe-eval'",document.csp)
        for forbidden in ('localStorage','sessionStorage','indexedDB','document.cookie','console.log','fetch(', 'XMLHttpRequest','sendBeacon','WebSocket'):
            self.assertNotIn(forbidden,document.scripts[0])
        subprocess.run([sys.executable,str(ROOT/'tools/build_recovery.py'),'--check'],check=True,capture_output=True)

    def test_all_27_traceless_vectors(self):
        for vector in FIXTURES:
            with self.subTest(id=vector['id']):
                self.assertEqual(recover(vector['request']),{key:vector['expected']['result'][key] for key in FIELDS})

    def test_trace_paths_are_not_called(self):
        with patch('autarke.handle',side_effect=AssertionError('trace')),patch('autarke.sector_keys',side_effect=AssertionError('trace')),patch('autarke.HmacStream',side_effect=AssertionError('trace')):
            result=recover(FIXTURES[0]['request'])
            self.assertEqual(set(result),set(FIELDS))

    def test_invalid_inputs(self):
        base=FIXTURES[0]['request']
        for fields in [{'revision':0},{'username':'😀'*257},{'username':'a\0'},{'domain':'a..b'},{'mnemonic':'abandon '*24},{'profile':'unknown'},{'protocol':'v2'},{'passphrase':''}]:
            with self.subTest(fields=tuple(fields)),self.assertRaises(ProtocolError): recover({**base,**fields})

    def test_redirected_io_and_secret_arguments_refused(self):
        command=[sys.executable,str(ROOT/'recovery_cli.py')]
        for args in [[],['--seed','fictional-secret-argument']]:
            result=subprocess.run(command+args,input=b'',capture_output=True,check=False)
            self.assertEqual(result.returncode,2)
            self.assertNotIn(b'fictional-secret-argument',result.stdout+result.stderr)
            self.assertNotIn(b'Traceback',result.stdout+result.stderr)

    def test_interactive_english_reveal(self):
        code,output=terminal_session('en',True)
        self.assertEqual(code,0)
        expected=recover({**FIXTURES[0]['request'],'username':'hidden-public-username'})['password']
        self.assertEqual(output.count(expected),1)
        self.assertIn('Password: '+expected,output)
        self.assertNotIn(FIXTURES[0]['request']['mnemonic'],output)
        self.assertNotIn('hidden-public-username',output)
        self.assertNotIn('prk_hex',output)

    def test_interactive_spanish_discard(self):
        code,output=terminal_session('es',False)
        self.assertEqual(code,0)
        expected=recover({**FIXTURES[0]['request'],'username':'hidden-public-username'})['password']
        self.assertNotIn(expected,output)
        self.assertNotIn(FIXTURES[0]['request']['mnemonic'],output)
        self.assertIn('Sesión terminada',output)

    def test_interactive_invalid_seed(self):
        code,output=terminal_session('en',False,True)
        self.assertEqual(code,2)
        self.assertNotIn('abandon abandon',output)
        self.assertNotIn('Traceback',output)
        self.assertIn('Recovery failed',output)


if __name__=='__main__': unittest.main()
