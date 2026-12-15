# M5 sovereign recovery

[Español](docs/es/SOVEREIGN_RECOVERY.md)

Use a disposable offline installation. Select a whole backup or two distinct same-set parts. If supplying three, require consistency of all pairs. Structure verification and authenticated recovery are distinct. Read the 24 words without echo, derive temporary keys, verify and display only counts and backup date before any import. A backup may predate important changes. Restore into an empty installation after explicit authorization and enroll a new device key. Retain the original until the restored vault, known credentials and included history are independently checked. Protect the seed independently of the files. A public test phrase must never protect actual data.

## Independent terminal

Prepare dependencies before disconnecting. From the project root, run:

```sh
python3 -m venv build/m5-python
build/m5-python/bin/python -m pip install -r reference/python/requirements-m5.txt
build/m5-python/bin/python sovereign_recovery_cli.py --lang en
```

Enter either one whole-file path, two matching fragment paths, or all three paths for consistency checking. Enter the phrase when prompted. The default terminal output shows the verification result, counts and date. Type `SHOW` only to display plaintext JSON and readable historical events. Terminal scrollback, recording, and memory can retain the displayed material. The CLI writes no export file. For a test with public inputs, use the [frozen fixture](tests/vectors/sovereign-m5-v1.json).

In the macOS recovery panel select the whole backup or parts, verify, review the summary, then re-enter the words and explicitly authorize restoration into an empty installation. The app verifies the same ciphertext again before committing. Keep independent copies until new-installation checks pass.

## Verification after macOS restoration

Close and reopen the new installation, unlock with macOS, and compare the operational records and included history. A new certified device public key is expected. In QA, the [acceptance record](M5_ACCEPTANCE.md) reports all four signed paths from the whole file and each pair. The four signed restores used a conventional fixture. A richer export from the signed migrated app was authenticated independently and all three deterministic revisions matched M3.
