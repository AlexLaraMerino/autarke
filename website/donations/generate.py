"""Generate local donation QR PNGs from the signed text. Requires qrcode and Pillow."""
from pathlib import Path
import qrcode

root = Path(__file__).resolve().parent
signed = (root / 'donations.txt').read_text().splitlines()
alphabet = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l'
for prefix, name, size, checksum in (
    ('sp', 'silent', 66, 0x2bc830a3), ('bc', 'onchain', 20, 1),
):
    address, = (line for line in signed if line.startswith(prefix + '1'))
    hrp, data = address.rsplit('1', 1)
    values = [alphabet.index(c) for c in data]
    assert hrp == prefix and values[0] == 0
    check = 1
    for value in [ord(c) >> 5 for c in hrp] + [0] + [ord(c) & 31 for c in hrp] + values:
        top = check >> 25
        check = ((check & 0x1ffffff) << 5) ^ value
        for i, mask in enumerate((0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3)):
            if (top >> i) & 1:
                check ^= mask
    assert check == checksum
    bits = ''.join(f'{v:05b}' for v in values[1:-6])
    assert len(bits) - size * 8 in range(5) and '1' not in bits[size * 8:]
    if prefix == 'sp':
        p = 2**256 - 2**32 - 977
        payload = int(bits[:size * 8], 2).to_bytes(size, 'big')
        for offset in (0, 33):
            x = int.from_bytes(payload[offset + 1:offset + 33], 'big')
            assert payload[offset] in (2, 3) and x < p
            assert pow((x**3 + 7) % p, (p - 1) // 2, p) == 1
    code = qrcode.QRCode(box_size=8, border=4)
    code.add_data(address)
    code.make(fit=True)
    code.make_image(fill_color='black', back_color='white').save(root / (name + '.png'))
