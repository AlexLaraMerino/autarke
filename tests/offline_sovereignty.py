"""Require OS denial before exercising M5 portability and real filesystem checks."""
import errno
import socket
import subprocess
import sys

try:
    socket.create_connection(('127.0.0.1',9),timeout=1)
except OSError as error:
    if error.errno not in (errno.EPERM,errno.EACCES):
        raise SystemExit('OS denial not demonstrated')
else:
    raise SystemExit('IP was permitted')
print('M5 OS IP denial independently demonstrated',flush=True)
subprocess.run([sys.executable,'-m','unittest','discover','-s','tests','-p','test_sovereign.py','-v'],check=True)
subprocess.run([sys.argv[1]],check=True)
