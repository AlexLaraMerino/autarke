"""Build a separate real-OS probe from production services; never a mock backend.
Run only after build_macos.py has validated and signed the local macOS profile.
"""
from pathlib import Path
import argparse,plistlib,shutil,subprocess
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument('--identity',required=True);args=parser.parse_args()
production=ROOT/'build/macos/Autarke.app'
subprocess.run(['codesign','--verify','--strict',str(production)],check=True)
profile=production/'Contents/embedded.provisionprofile'
if not profile.is_file():raise SystemExit('A provisioned production build is required; no weaker test signing mode.')
app=ROOT/'build/acceptance/KeychainProbe.app';exe=app/'Contents/MacOS/KeychainProbe';exe.parent.mkdir(parents=True,exist_ok=True)
sources=sorted(p for p in (ROOT/'apps/macos/Sources').glob('*.swift') if p.name not in ['Views.swift','AutarkeApp.swift'])
subprocess.run(['swiftc','-parse-as-library','-swift-version','5','-import-objc-header',str(ROOT/'apps/macos/Bridge/autarke.h'),*[str(p) for p in sources],str(ROOT/'apps/macos/Tests/KeychainAcceptance.swift'),str(ROOT/'core/target/release/libautarke_core.a'),'-framework','Security','-framework','LocalAuthentication','-framework','AppKit','-framework','SwiftUI','-o',str(exe)],check=True)
(app/'Contents/Info.plist').write_bytes(plistlib.dumps({'CFBundleIdentifier':'org.autarkeproject.autarke','CFBundleExecutable':'KeychainProbe','CFBundleName':'Autarke Real Keychain Acceptance','CFBundlePackageType':'APPL'}))
shutil.copyfile(profile,app/'Contents/embedded.provisionprofile')
# Copy effective rights from the signed executable, not an independently relaxed set.
r=subprocess.run(['codesign','-d','--entitlements',':-',str(production)],capture_output=True,check=True)
rights=plistlib.loads(r.stdout)
if rights.get('keychain-access-groups') != [rights.get('com.apple.application-identifier')]:raise SystemExit('Unexpected production access groups')
file=ROOT/'build/acceptance/probe-entitlements.plist';file.write_bytes(plistlib.dumps(rights))
subprocess.run(['codesign','--force','--sign',args.identity,'--options','runtime','--timestamp=none','--entitlements',str(file),str(app)],check=True)
subprocess.run(['codesign','--verify','--strict',str(app)],check=True)
print(exe)
