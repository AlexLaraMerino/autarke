"""Run M3 checks inside an OS policy which denies all network access."""
import argparse
import errno
from pathlib import Path
import socket
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument('--browsers',action='store_true')
parser.add_argument('--browser',action='append',choices=['chromium','firefox','webkit'],default=[])
args=parser.parse_args()
try:
    socket.create_connection(('127.0.0.1',9),timeout=1)
except OSError as error:
    if error.errno not in (errno.EPERM,errno.EACCES):
        raise SystemExit('Network denial not proved: expected EPERM/EACCES')
else:
    raise SystemExit('Network was not blocked')
print('OS network denial independently proved: PASS',flush=True)
commands=[['node','tests/js_recovery.cjs'],
          [sys.executable,'-m','unittest','discover','-s','tests','-p','test_recovery.py','-v']]
if args.browsers or args.browser: commands.append(['node','tests/browser_recovery.cjs']+args.browser)
for command in commands:
    subprocess.run(command,cwd=ROOT,check=True,timeout=180)
print('M3 offline suite: PASS',flush=True)
