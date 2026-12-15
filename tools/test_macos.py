"""Compile/run native tests. Real authentication is never replaced by a success mock."""
from pathlib import Path
import subprocess
import os
import shutil
ROOT=Path(__file__).resolve().parents[1]
env=os.environ.copy();cargo=shutil.which('cargo')
if not cargo:
 cache=Path.home()/'.cache/autarke-m2';cargo=str(cache/'cargo/bin/cargo');env.update(CARGO_HOME=str(cache/'cargo'),RUSTUP_HOME=str(cache/'rustup'))
subprocess.run([cargo,'build','--manifest-path',str(ROOT/'core/Cargo.toml'),'--release','--offline','--locked','--no-default-features','--features','runtime','--lib'],env=env,check=True)
output=ROOT/'build/tests';output.mkdir(parents=True,exist_ok=True)
sources=[p for p in (ROOT/'apps/macos/Sources').glob('*.swift') if p.name not in ['Views.swift','AutarkeApp.swift']]
subprocess.run(['swiftc','-parse-as-library','-swift-version','5','-DTESTING','-import-objc-header',str(ROOT/'apps/macos/Bridge/autarke.h'),*[str(p) for p in sources],str(ROOT/'apps/macos/Tests/NativeTests.swift'),str(ROOT/'core/target/release/libautarke_core.a'),'-framework','Security','-framework','LocalAuthentication','-framework','AppKit','-framework','SwiftUI','-o',str(output/'native-tests')],check=True)
subprocess.run([str(output/'native-tests')],check=True,timeout=60)
