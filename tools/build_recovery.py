"""Deterministically bundle the local recovery page; no runtime/build downloads."""
import argparse
import base64
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def build():
    wordlist = (ROOT / "reference/python/english.txt").read_bytes()
    assert hashlib.sha256(wordlist).hexdigest() == "2f5eed53a4727b4bf8880d8f3f199efc90e58503646d9ff8eff3a2ed3b24dbda"
    engine = (ROOT / "recovery/engine.js").read_text()
    ui = (ROOT / "recovery/ui.js").read_text()
    script = '\n(() => {\n"use strict";\nconst wordlistText = ' + json.dumps(wordlist.decode("ascii")) + ';\n' + engine + '\n' + ui + '\n})();\n'
    style = (ROOT / "recovery/style.css").read_text()
    def digest(value):
        return base64.b64encode(hashlib.sha256(value.encode("utf-8")).digest()).decode("ascii")
    csp = (f"default-src 'none'; script-src 'sha256-{digest(script)}'; style-src 'sha256-{digest(style)}'; "
           "connect-src 'none'; img-src 'none'; font-src 'none'; object-src 'none'; base-uri 'none'; "
           "form-action 'none'; frame-src 'none'; child-src 'none'; worker-src 'none'; media-src 'none'; manifest-src 'none'")
    template = (ROOT / "recovery/layout.html").read_text()
    license_text = (ROOT / "THIRD_PARTY_NOTICES.md").read_text().split("```text\n", 1)[1].split("```", 1)[0]
    notice = "<!-- Bundled BIP39 English wordlist: MIT. Authors: Marek Palatinus, Pavol Rusnak, Aaron Voisine, Sean Bowe.\nSource: https://github.com/bitcoin/bips/blob/master/bip-0039/english.txt\n" + license_text + "-->\n"
    template = template.replace("</head>", notice + "</head>")
    return template.replace("{{CSP}}", csp).replace("{{STYLE}}", style).replace("{{SCRIPT}}", script)

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    output = build()
    path = ROOT / "recovery.html"
    checksum = hashlib.sha256(output.encode("utf-8")).hexdigest() + "  recovery.html\n"
    checksum_path = ROOT / "recovery.html.sha256"
    if args.check:
        if not path.exists() or path.read_text() != output or not checksum_path.exists() or checksum_path.read_text() != checksum:
            raise SystemExit("recovery.html differs from its sources")
        print("Standalone bundle and CSP hashes: PASS")
    else:
        path.write_text(output)
        checksum_path.write_text(checksum)
        print("Built recovery.html")
