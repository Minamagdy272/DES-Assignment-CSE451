#!/usr/bin/env python3
"""Reference DES (ECB) used as a test oracle for the CSE451 DES assignment.

Usage (same shape as the assignment):
    python des_ref.py e KEYFILE PLAINTEXT CIPHERTEXT
    python des_ref.py d KEYFILE CIPHERTEXT PLAINTEXT
    python des_ref.py selftest            # checks the published vectors
    python des_ref.py vectors OUTDIR      # writes key files + sample inputs + expected outputs

Key file: exactly 8 raw bytes, or 16 hex digits as text (surrounding whitespace ignored).
This mirrors the loader the team agreed to write until the key format is confirmed.
It is slow on purpose (clarity over speed); use it for small files only.
"""
import os, sys

IP = [58, 50, 42, 34, 26, 18, 10, 2, 60, 52, 44, 36, 28, 20, 12, 4, 62, 54, 46, 38, 30, 22, 14, 6, 64, 56, 48, 40, 32, 24, 16, 8, 57, 49, 41, 33, 25, 17, 9, 1, 59, 51, 43, 35, 27, 19, 11, 3, 61, 53, 45, 37, 29, 21, 13, 5, 63, 55, 47, 39, 31, 23, 15, 7]
FP = [40, 8, 48, 16, 56, 24, 64, 32, 39, 7, 47, 15, 55, 23, 63, 31, 38, 6, 46, 14, 54, 22, 62, 30, 37, 5, 45, 13, 53, 21, 61, 29, 36, 4, 44, 12, 52, 20, 60, 28, 35, 3, 43, 11, 51, 19, 59, 27, 34, 2, 42, 10, 50, 18, 58, 26, 33, 1, 41, 9, 49, 17, 57, 25]
E = [32, 1, 2, 3, 4, 5, 4, 5, 6, 7, 8, 9, 8, 9, 10, 11, 12, 13, 12, 13, 14, 15, 16, 17, 16, 17, 18, 19, 20, 21, 20, 21, 22, 23, 24, 25, 24, 25, 26, 27, 28, 29, 28, 29, 30, 31, 32, 1]
P = [16, 7, 20, 21, 29, 12, 28, 17, 1, 15, 23, 26, 5, 18, 31, 10, 2, 8, 24, 14, 32, 27, 3, 9, 19, 13, 30, 6, 22, 11, 4, 25]
PC1 = [57, 49, 41, 33, 25, 17, 9, 1, 58, 50, 42, 34, 26, 18, 10, 2, 59, 51, 43, 35, 27, 19, 11, 3, 60, 52, 44, 36, 63, 55, 47, 39, 31, 23, 15, 7, 62, 54, 46, 38, 30, 22, 14, 6, 61, 53, 45, 37, 29, 21, 13, 5, 28, 20, 12, 4]
PC2 = [14, 17, 11, 24, 1, 5, 3, 28, 15, 6, 21, 10, 23, 19, 12, 4, 26, 8, 16, 7, 27, 20, 13, 2, 41, 52, 31, 37, 47, 55, 30, 40, 51, 45, 33, 48, 44, 49, 39, 56, 34, 53, 46, 42, 50, 36, 29, 32]
SHIFTS = [1, 1, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 1]
SBOX = [
    [14, 4, 13, 1, 2, 15, 11, 8, 3, 10, 6, 12, 5, 9, 0, 7, 0, 15, 7, 4, 14, 2, 13, 1, 10, 6, 12, 11, 9, 5, 3, 8, 4, 1, 14, 8, 13, 6, 2, 11, 15, 12, 9, 7, 3, 10, 5, 0, 15, 12, 8, 2, 4, 9, 1, 7, 5, 11, 3, 14, 10, 0, 6, 13],
    [15, 1, 8, 14, 6, 11, 3, 4, 9, 7, 2, 13, 12, 0, 5, 10, 3, 13, 4, 7, 15, 2, 8, 14, 12, 0, 1, 10, 6, 9, 11, 5, 0, 14, 7, 11, 10, 4, 13, 1, 5, 8, 12, 6, 9, 3, 2, 15, 13, 8, 10, 1, 3, 15, 4, 2, 11, 6, 7, 12, 0, 5, 14, 9],
    [10, 0, 9, 14, 6, 3, 15, 5, 1, 13, 12, 7, 11, 4, 2, 8, 13, 7, 0, 9, 3, 4, 6, 10, 2, 8, 5, 14, 12, 11, 15, 1, 13, 6, 4, 9, 8, 15, 3, 0, 11, 1, 2, 12, 5, 10, 14, 7, 1, 10, 13, 0, 6, 9, 8, 7, 4, 15, 14, 3, 11, 5, 2, 12],
    [7, 13, 14, 3, 0, 6, 9, 10, 1, 2, 8, 5, 11, 12, 4, 15, 13, 8, 11, 5, 6, 15, 0, 3, 4, 7, 2, 12, 1, 10, 14, 9, 10, 6, 9, 0, 12, 11, 7, 13, 15, 1, 3, 14, 5, 2, 8, 4, 3, 15, 0, 6, 10, 1, 13, 8, 9, 4, 5, 11, 12, 7, 2, 14],
    [2, 12, 4, 1, 7, 10, 11, 6, 8, 5, 3, 15, 13, 0, 14, 9, 14, 11, 2, 12, 4, 7, 13, 1, 5, 0, 15, 10, 3, 9, 8, 6, 4, 2, 1, 11, 10, 13, 7, 8, 15, 9, 12, 5, 6, 3, 0, 14, 11, 8, 12, 7, 1, 14, 2, 13, 6, 15, 0, 9, 10, 4, 5, 3],
    [12, 1, 10, 15, 9, 2, 6, 8, 0, 13, 3, 4, 14, 7, 5, 11, 10, 15, 4, 2, 7, 12, 9, 5, 6, 1, 13, 14, 0, 11, 3, 8, 9, 14, 15, 5, 2, 8, 12, 3, 7, 0, 4, 10, 1, 13, 11, 6, 4, 3, 2, 12, 9, 5, 15, 10, 11, 14, 1, 7, 6, 0, 8, 13],
    [4, 11, 2, 14, 15, 0, 8, 13, 3, 12, 9, 7, 5, 10, 6, 1, 13, 0, 11, 7, 4, 9, 1, 10, 14, 3, 5, 12, 2, 15, 8, 6, 1, 4, 11, 13, 12, 3, 7, 14, 10, 15, 6, 8, 0, 5, 9, 2, 6, 11, 13, 8, 1, 4, 10, 7, 9, 5, 0, 15, 14, 2, 3, 12],
    [13, 2, 8, 4, 6, 15, 11, 1, 10, 9, 3, 14, 5, 0, 12, 7, 1, 15, 13, 8, 10, 3, 7, 4, 12, 5, 6, 11, 0, 14, 9, 2, 7, 11, 4, 1, 9, 12, 14, 2, 0, 6, 10, 13, 15, 3, 5, 8, 2, 1, 14, 7, 4, 10, 8, 13, 15, 12, 9, 0, 3, 5, 6, 11],
]


def permute(value, table, in_bits):
    out = 0
    for src in table:
        out = (out << 1) | ((value >> (in_bits - src)) & 1)
    return out

def load_key(raw):
    if len(raw) == 8:
        return int.from_bytes(raw, "big")
    txt = raw.decode("ascii", "strict").strip()
    if len(txt) == 16:
        return int(txt, 16)
    raise ValueError("key file must be 8 raw bytes or 16 hex digits")

def subkeys(key):
    cd = permute(key, PC1, 64)
    c, d = cd >> 28, cd & 0xFFFFFFF
    keys = []
    for s in SHIFTS:
        c = ((c << s) | (c >> (28 - s))) & 0xFFFFFFF
        d = ((d << s) | (d >> (28 - s))) & 0xFFFFFFF
        keys.append(permute((c << 28) | d, PC2, 56))
    return keys

def f(r, k):
    x = permute(r, E, 32) ^ k
    out = 0
    for i in range(8):
        six = (x >> (42 - 6 * i)) & 0x3F
        row = ((six >> 4) & 2) | (six & 1)
        col = (six >> 1) & 0xF
        out = (out << 4) | SBOX[i][row * 16 + col]
    return permute(out, P, 32)

def des_block(block, keys):
    b = permute(block, IP, 64)
    l, r = b >> 32, b & 0xFFFFFFFF
    for k in keys:
        l, r = r, l ^ f(r, k)
    return permute((r << 32) | l, FP, 64)

def crypt(data, key, decrypt=False):
    if len(data) % 8:
        raise ValueError("input size must be a multiple of 8 bytes")
    ks = subkeys(key)
    if decrypt:
        ks = ks[::-1]
    out = bytearray()
    for i in range(0, len(data), 8):
        blk = int.from_bytes(data[i:i + 8], "big")
        out += des_block(blk, ks).to_bytes(8, "big")
    return bytes(out)

VECTORS = [
    ("133457799BBCDFF1", "0123456789ABCDEF", "85E813540F0AB405"),
    ("0E329232EA6D0D73", "8787878787878787", "0000000000000000"),
    ("0101010101010101", "8000000000000000", "95F8A5E5DD31D900"),
]

def selftest():
    ok = True
    for k, p, c in VECTORS:
        key = int(k, 16)
        got = crypt(bytes.fromhex(p), key).hex().upper()
        back = crypt(bytes.fromhex(c), key, True).hex().upper()
        good = got == c and back == p
        ok &= good
        print("PASS" if good else "FAIL", k, p, "->", got)
    return ok

def make_vectors(outdir):
    os.makedirs(outdir, exist_ok=True)
    key = 0x133457799BBCDFF1
    plain = bytes.fromhex("0123456789ABCDEF" * 2 + "0000000000000000")
    files = {
        "key_raw.bin": key.to_bytes(8, "big"),
        "key_hex.txt": b"133457799BBCDFF1",
        "key_hex_lf.txt": b"133457799BBCDFF1\n",
        "key_hex_crlf.txt": b"133457799BBCDFF1\r\n",
        "plain_3blocks.bin": plain,
        "cipher_3blocks_expected.bin": crypt(plain, key),
        "plain_1block.bin": bytes.fromhex("0123456789ABCDEF"),
        "cipher_1block_expected.bin": bytes.fromhex("85E813540F0AB405"),
        "empty.bin": b"",
    }
    for name, data in files.items():
        with open(os.path.join(outdir, name), "wb") as fh:
            fh.write(data)
    print("wrote", len(files), "files to", outdir)

def main(argv):
    if len(argv) == 2 and argv[1] == "selftest":
        return 0 if selftest() else 1
    if len(argv) == 3 and argv[1] == "vectors":
        make_vectors(argv[2])
        return 0
    if len(argv) == 5 and argv[1] in ("e", "d"):
        with open(argv[2], "rb") as fh:
            key = load_key(fh.read())
        with open(argv[3], "rb") as fh:
            data = fh.read()
        with open(argv[4], "wb") as fh:
            fh.write(crypt(data, key, argv[1] == "d"))
        return 0
    print(__doc__)
    return 1

if __name__ == "__main__":
    sys.exit(main(sys.argv))
