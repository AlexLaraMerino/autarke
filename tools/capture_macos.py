"""Capture the real SwiftUI views with an explicitly labeled fictional test session."""
from pathlib import Path
import plistlib, subprocess, platform, sys
sovereign = "--sovereign" in sys.argv[1:]
ROOT=Path(__file__).resolve().parents[1]
app=ROOT/('build/tests/AutarkeM5UICapture.app' if sovereign else 'build/tests/AutarkeUICapture.app')
macos=app/'Contents/MacOS';macos.mkdir(parents=True,exist_ok=True)
sources=[p for p in (ROOT/'apps/macos/Sources').glob('*.swift') if p.name!='AutarkeApp.swift']
subprocess.run(['swiftc','-parse-as-library','-swift-version','5','-DTESTING',*(['-DSOVEREIGN'] if sovereign else []),'-target',platform.machine()+'-apple-macosx14.0','-import-objc-header',str(ROOT/'apps/macos/Bridge/autarke.h'),*[str(p) for p in sources],str(ROOT/'apps/macos/Tests/UICapture.swift'),str(ROOT/'core/target/release/libautarke_core.a'),'-framework','Security','-framework','LocalAuthentication','-framework','AppKit','-framework','SwiftUI','-o',str(macos/'AutarkeUICapture')],check=True)
(app/'Contents/Info.plist').write_bytes(plistlib.dumps({'CFBundleIdentifier':'org.autarkeproject.autarke.ui-tests','CFBundleExecutable':'AutarkeUICapture','CFBundleName':'AutarkeUICapture','CFBundlePackageType':'APPL','LSMinimumSystemVersion':'14.0'}))
subprocess.run(['codesign','--force','--sign','-',str(app)],check=True)
folder=ROOT/'docs/screenshots';folder.mkdir(exist_ok=True)
captures = [('m5-sovereignty-es',['--sovereignty']),('m5-sovereignty-en',['--sovereignty','--english','--light'])] if sovereign else [('m4-onboarding-es',['--onboarding']),('m4-credentials-es',[]),('m4-settings-en-light',['--english','--light','--settings'])]
for name,args in captures:
    target=folder/(name+'.png')
    if target.exists():target.unlink()
    subprocess.run([str(macos/'AutarkeUICapture'),*args,str(target)],check=True,timeout=30)
    if not target.is_file():raise SystemExit('UI capture did not produce '+target.name)
    print(target)
