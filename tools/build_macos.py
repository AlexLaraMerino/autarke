"""Build offline after dependency preparation. Never creates Apple identifiers/profiles."""
import argparse
import fnmatch
import datetime
import hashlib
import json
import re
import os
from pathlib import Path
import platform
import plistlib
import shutil
import subprocess

ROOT=Path(__file__).resolve().parents[1]
BUNDLE_ID='org.autarkeproject.autarke'
parser=argparse.ArgumentParser()
parser.add_argument('--profile',type=Path)
parser.add_argument('--identity')
parser.add_argument('--sovereign',action='store_true',help='Compile the experimental M5 target in a separate build directory')
parser.add_argument('--sovereign-qa',action='store_true',help='Use a separate fictional M5 data directory and Keychain service')
parser.add_argument('--qa-slot',choices=['migration','whole','ab','ac','bc','closure'],help='Use an isolated fictional acceptance installation')
args=parser.parse_args()
if args.sovereign_qa and not args.sovereign:parser.error('--sovereign-qa requires --sovereign')
if args.qa_slot and args.sovereign_qa:parser.error('Choose the original QA installation or a named QA slot')
if args.qa_slot not in (None,'migration') and not args.sovereign:parser.error('M4 QA is only used for the migration source')
if args.profile and not args.identity:parser.error('--profile requires an explicit --identity for codesign')
if args.identity and not args.profile:parser.error('Do not supply an identity without its authorized macOS profile')
env=os.environ.copy()
cargo=shutil.which('cargo')
if not cargo:
    cache=Path.home()/'.cache/autarke-m2'
    cargo=str(cache/'cargo/bin/cargo')
    env.update(CARGO_HOME=str(cache/'cargo'),RUSTUP_HOME=str(cache/'rustup'))
if args.qa_slot:
    output=ROOT/f"build/macos-qa-{args.qa_slot}-m{5 if args.sovereign else 4}"
else:
    output=ROOT/('build/macos-m5-qa' if args.sovereign_qa else 'build/macos-m5' if args.sovereign else 'build/macos')
app=output/'Autarke.app'
macos=app/'Contents/MacOS';macos.mkdir(parents=True,exist_ok=True)
resources=app/'Contents/Resources';resources.mkdir(exist_ok=True)
entitlements={'com.apple.security.app-sandbox':True}
if args.sovereign:
    entitlements['com.apple.security.files.user-selected.read-write']=True
    entitlements['com.apple.security.files.bookmarks.app-scope']=True
profile_destination=app/'Contents/embedded.provisionprofile'
if args.profile:
    result=subprocess.run(['security','cms','-D','-i',str(args.profile.expanduser().resolve())],check=True,capture_output=True)
    profile=plistlib.loads(result.stdout)
    if 'OSX' not in profile.get('Platform',[]):raise SystemExit('A macOS/OSX provisioning profile is required; iOS profiles are not reused.')
    now=datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)
    if not (profile.get('CreationDate',now)<=now<profile.get('ExpirationDate',now)):
        raise SystemExit('Provisioning profile is not currently valid.')
    hardware=json.loads(subprocess.run(['system_profiler','SPHardwareDataType','-json'],check=True,capture_output=True).stdout)['SPHardwareDataType'][0]
    # Apple silicon provisioning UDID differs from the hardware/platform UUID.
    device=hardware.get('provisioning_UDID') or hardware.get('platform_UUID')
    if not device or device not in profile.get('ProvisionedDevices',[]):
        raise SystemExit('This Mac provisioning UDID is not authorized by the profile.')
    identities=subprocess.run(['security','find-identity','-v','-p','codesigning'],check=True,capture_output=True,text=True).stdout
    available=re.findall(r'([A-Fa-f0-9]{40}) "([^"\n]+)"',identities)
    matching=[(fingerprint.upper(),name) for fingerprint,name in available if args.identity.upper()==fingerprint.upper() or args.identity==name]
    if len(matching)!=1:raise SystemExit('Choose one exact valid signing identity name or SHA-1 fingerprint.')
    fingerprint,identity_name=matching[0]
    certificates=[cert for cert in profile.get('DeveloperCertificates',[]) if hashlib.sha1(cert).hexdigest().upper()==fingerprint]
    if len(certificates)!=1:raise SystemExit('Selected signing certificate is not authorized by the profile.')
    subject=subprocess.run(['openssl','x509','-inform','DER','-noout','-subject','-nameopt','RFC2253'],input=certificates[0],check=True,capture_output=True).stdout.decode()
    rights=profile.get('Entitlements',{})
    allowed=rights.get('com.apple.application-identifier','')
    team=rights.get('com.apple.developer.team-identifier','')
    if team not in profile.get('TeamIdentifier',[]) or not re.search(r'(?:^|,)OU='+re.escape(team)+r'(?:,|$)',subject.split('subject=',1)[-1].strip()):
        raise SystemExit('Certificate, profile and entitlement teams do not agree.')
    identifier=team+'.'+BUNDLE_ID
    if not team or not fnmatch.fnmatchcase(identifier,allowed):raise SystemExit('Profile does not authorize the Autarke application identifier.')
    if not any(fnmatch.fnmatchcase(identifier,pattern) for pattern in rights.get('keychain-access-groups',[])):raise SystemExit('Profile does not authorize the Autarke Keychain group.')
    entitlements.update({'com.apple.application-identifier':identifier,'com.apple.developer.team-identifier':team,'keychain-access-groups':[identifier]})
    shutil.copyfile(args.profile.expanduser().resolve(),profile_destination)
    args.identity=fingerprint
    print('Validated macOS profile, certificate, team, App ID, Keychain group and this Mac provisioning UDID.',flush=True)
else:
    if profile_destination.exists():profile_destination.unlink()
    print('Preview build: no macOS provisioning profile; real Data Protection Keychain workflows fail closed.',flush=True)
subprocess.run([cargo,'build','--manifest-path',str(ROOT/'core/Cargo.toml'),'--release','--offline','--locked','--no-default-features','--features','sovereign' if args.sovereign else 'runtime','--lib'],env=env,check=True)
sources=sorted((ROOT/'apps/macos/Sources').glob('*.swift'))
defines=[]
if args.sovereign:defines.append('-DSOVEREIGN')
if args.sovereign_qa:defines.append('-DSOVEREIGN_QA')
if args.qa_slot:defines.append('-DAUTARKE_QA')
subprocess.run(['swiftc','-parse-as-library','-swift-version','5',*defines,'-target',platform.machine()+'-apple-macosx14.0','-import-objc-header',str(ROOT/'apps/macos/Bridge/autarke.h'),*[str(p) for p in sources],str(ROOT/'core/target/release/libautarke_core.a'),'-framework','Security','-framework','LocalAuthentication','-framework','AppKit','-framework','SwiftUI','-o',str(macos/'Autarke')],check=True)
info={'CFBundleIdentifier':BUNDLE_ID,'CFBundleName':'Autarké','CFBundleDisplayName':'Autarké','CFBundleExecutable':'Autarke','CFBundlePackageType':'APPL','CFBundleShortVersionString':'0.4.0','CFBundleVersion':'4','LSMinimumSystemVersion':'14.0','NSHighResolutionCapable':True,'CFBundleDevelopmentRegion':'en','CFBundleLocalizations':['en','es']}
if args.sovereign_qa:info.update(CFBundleName='Autarké M5 QA',CFBundleDisplayName='Autarké M5 QA')
if args.qa_slot:
    display=f"Autarké QA {args.qa_slot} M{5 if args.sovereign else 4}"
    info.update(CFBundleName=display,CFBundleDisplayName=display,AutarkeQASlot=args.qa_slot)
if args.sovereign:info.update(CFBundleShortVersionString='0.5.0',CFBundleVersion='5')
(app/'Contents/Info.plist').write_bytes(plistlib.dumps(info))
rights_file=output/'Autarke.entitlements'
rights_file.write_bytes(plistlib.dumps(entitlements))
subprocess.run(['codesign','--force','--sign',args.identity or '-','--options','runtime','--timestamp=none','--entitlements',str(rights_file),str(app)],check=True)
subprocess.run(['codesign','--verify','--strict',str(app)],check=True)
print('Built:',app)
