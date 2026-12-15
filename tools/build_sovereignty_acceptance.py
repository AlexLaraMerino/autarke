"""Sign the separate M5 acceptance probe with the migration slot's real grants."""
import argparse
from pathlib import Path
import plistlib
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--identity', required=True)
parser.add_argument('--fictional-backup', type=Path, required=True)
parser.add_argument('--slot', choices=['migration','closure'], default='migration')
parser.add_argument('--fixture-parts',type=Path,nargs=3)
args = parser.parse_args()
source = ROOT / f'build/macos-qa-{args.slot}-m5/Autarke.app'
output = ROOT / ('build/m5-acceptance/AutarkeM5Probe.app' if args.slot=='migration' else
                 'build/m5-closure/AutarkeClosureProbe.app')
subprocess.run(['codesign', '--verify', '--strict', str(source)], check=True)
info = plistlib.loads((source / 'Contents/Info.plist').read_bytes())
if info.get('AutarkeQASlot') != args.slot or info.get('CFBundleVersion') != '5':
    raise SystemExit('A matching signed M5 QA build is required.')
rights = plistlib.loads(subprocess.run(['codesign', '-d', '--entitlements', '-', '--xml', str(source)],
                                     check=True, capture_output=True).stdout)
if not rights.get('com.apple.security.app-sandbox') or any(
        item.startswith('com.apple.security.network.') for item in rights):
    raise SystemExit('The signed probe needs App Sandbox and no network grants.')
profile = source / 'Contents/embedded.provisionprofile'
if not profile.is_file() or rights.get('keychain-access-groups') != [rights.get('com.apple.application-identifier')]:
    raise SystemExit('The signed QA profile and approved Keychain group are required.')
macos = output / 'Contents/MacOS'
resources = output / 'Contents/Resources'
for directory in (macos, resources):
    directory.mkdir(parents=True, exist_ok=True)
shutil.copyfile(profile, output / 'Contents/embedded.provisionprofile')
shutil.copyfile(args.fictional_backup, resources / 'qa-whole.autarke')
if args.fixture_parts:
    for index, part in enumerate(args.fixture_parts,1):
        shutil.copyfile(part, resources / f'closure-{index}.autarkepart')
info.update(CFBundleName='Autarké M5 Acceptance Probe', CFBundleDisplayName='Autarké M5 Acceptance Probe')
(output / 'Contents/Info.plist').write_bytes(plistlib.dumps(info))
rights_path = output.parent / 'probe-entitlements.plist'
rights_path.write_bytes(plistlib.dumps(rights))
exe = macos / 'Autarke'
sources = ['Models', 'CryptoBridge', 'VaultStore', 'Sovereignty', 'SovereigntyEnrollment',
           'KeychainStore', 'IdentityTransactions', 'AppModel']
subprocess.run(['swiftc', '-parse-as-library', '-O', '-swift-version', '5', '-DSOVEREIGN', '-DAUTARKE_QA',
                '-import-objc-header', 'apps/macos/Bridge/autarke.h',
                *[f'apps/macos/Sources/{name}.swift' for name in sources],
                'apps/macos/Tests/SovereigntyAcceptance.swift', 'apps/macos/Tests/SovereigntyClosureProbe.swift', 'core/target/release/libautarke_core.a',
                '-framework', 'Security', '-framework', 'LocalAuthentication',
                '-framework', 'AppKit', '-framework', 'SwiftUI', '-o', str(exe)], cwd=ROOT, check=True)
subprocess.run(['codesign', '--force', '--sign', args.identity, '--options', 'runtime', '--timestamp=none',
                '--entitlements', str(rights_path), str(output)], check=True)
subprocess.run(['codesign', '--verify', '--strict', str(output)], check=True)
print(exe)
