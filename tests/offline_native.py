"""Require OS IP denial before running prepared M4 native/independent checks."""
import errno
from pathlib import Path
import socket
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
try:
    socket.create_connection(('127.0.0.1',9),timeout=1)
except OSError as error:
    if error.errno not in (errno.EPERM,errno.EACCES):
        raise SystemExit('Network denial not proved: expected EPERM/EACCES')
else:
    raise SystemExit('Network was not blocked')
print('OS IP denial independently proved: PASS',flush=True)
for command in [[str(ROOT/'build/tests/native-tests')],
                [sys.executable,'-m','unittest','discover','-s','tests','-p','test_vault.py','-v'],
                [sys.executable,'-m','unittest','discover','-s','tests','-p','test_reference.py','-v']]:
    subprocess.run(command,cwd=ROOT,check=True,timeout=60)
print('M4 offline native/independent suites: PASS; signed Keychain acceptance is tested separately',flush=True)
