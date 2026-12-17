Autarké is free. Donations are voluntary and unlock no premium features. You can use Autarké without Bitcoin. The project sets no minimum amount. Network fees depend on the transaction.

## Bitcoin Mainnet

Silent Payments (BIP-352) is preferred and requires a compatible wallet. It reduces public linkage of received payments without guaranteeing absolute anonymity. The conventional address is the alternative. Reusing it allows received transactions to be publicly correlated.

## Verify the addresses

Download the document, detached signature, public key and fingerprint. Before importing, cross-check the full primary fingerprint through a trusted independent channel. Use the fingerprint published next to the key as a local reference. Then verify the signature with GnuPG.

```sh
gpg --import autarke-public-key.asc
gpg --fingerprint 3082240F06C561B762B27132396D8E902D51A23A
gpg --verify donations.txt.asc donations.txt
```

Confirm the fingerprint matches and compare both addresses with the signed document. A valid signature authenticates the bytes relative to the key. Trusting the identity requires verifying the fingerprint independently. A trust warning can coexist with a valid signature. OpenPGP does not prove control of Bitcoin keys.
