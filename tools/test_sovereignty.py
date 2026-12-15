"""Compile M5 native transaction checks and run Python/Rust interoperability offline."""
from pathlib import Path
import shutil
import os
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
env=os.environ.copy()
cargo=shutil.which('cargo')
if not cargo:
    cache=Path.home()/'.cache/autarke-m2'
    cargo=str(cache/'cargo/bin/cargo')
    env.update(CARGO_HOME=str(cache/'cargo'),RUSTUP_HOME=str(cache/'rustup'))
policy=['/usr/bin/sandbox-exec','-f','tests/offline.sb']
common=[cargo,'--offline','--locked']
crate=['--manifest-path','core/Cargo.toml','--features','sovereign']
subprocess.run(policy+['env',cargo,'test','--lib','--offline','--locked',*crate],cwd=ROOT,env=env,check=True)
subprocess.run(common+['build',*crate,'--release','--no-default-features','--lib'],cwd=ROOT,env=env,check=True)
native=ROOT/'build/tests/sovereignty-tests'
native.parent.mkdir(parents=True,exist_ok=True)
sources=['Models.swift','CryptoBridge.swift','VaultStore.swift','KeychainStore.swift','Sovereignty.swift',
         'SovereigntyEnrollment.swift','IdentityTransactions.swift','AppModel.swift']
subprocess.run(['swiftc','-parse-as-library','-swift-version','5','-DSOVEREIGN','-DTESTING','-import-objc-header','apps/macos/Bridge/autarke.h',
                *['apps/macos/Sources/'+name for name in sources],'apps/macos/Tests/SovereigntyTests.swift',
                'core/target/release/libautarke_core.a','-framework','AppKit','-framework','SwiftUI',
                '-framework','Security','-framework','LocalAuthentication','-o',str(native)],cwd=ROOT,check=True)
subprocess.run(policy+[sys.executable,'tests/offline_sovereignty.py',str(native)],cwd=ROOT,check=True,timeout=180)
