# Test vectors (all verified by running a reference implementation)

## Vector 1: the worked example used on every Notion page

| Item | Value |
|---|---|
| Key | `133457799BBCDFF1` |
| Plaintext | `0123456789ABCDEF` |
| Ciphertext | `85E813540F0AB405` |

Decrypting `85E813540F0AB405` with the same key (subkeys in reverse order) returns `0123456789ABCDEF`.

Intermediate values:

| Step | Value |
|---|---|
| PC1 output C0 / D0 | `F0CCAAF` / `556678F` (28 bits each) |
| After IP: L0 / R0 | `CC00CCFF` / `F0AAF0AA` |
| Round 1: E(R0) | `011110 100001 010101 010101 011110 100001 010101 010101` |
| Round 1: E(R0) XOR K1 | `011000 010001 011110 111010 100001 100110 010100 100111` |
| Round 1: S-box output | `0101 1100 1000 0010 1011 0101 1001 0111` |
| Round 1: F(R0, K1) after P | `234AA9BB` |
| Pre-output (R16 then L16) | `0A4CD995 43423234` |

Subkeys and per-round values (Ki = 48-bit subkey, F = F(R, Ki), then L and R after the round):

| Round | Ki | F(R, Ki) | L | R |
|---|---|---|---|---|
| 1 | `1B02EFFC7072` | `234AA9BB` | `F0AAF0AA` | `EF4A6544` |
| 2 | `79AED9DBC9E5` | `3CAB87A3` | `EF4A6544` | `CC017709` |
| 3 | `55FC8A42CF99` | `4D166EB0` | `CC017709` | `A25C0BF4` |
| 4 | `72ADD6DB351D` | `BB23774C` | `A25C0BF4` | `77220045` |
| 5 | `7CEC07EB53A8` | `2813ADC3` | `77220045` | `8A4FA637` |
| 6 | `63A53E507B2F` | `9E45CD2C` | `8A4FA637` | `E967CD69` |
| 7 | `EC84B7F618BC` | `8C051C27` | `E967CD69` | `064ABA10` |
| 8 | `F78A3AC13BFB` | `3C0E86F9` | `064ABA10` | `D5694B90` |
| 9 | `E0DBEBEDE781` | `22367C6A` | `D5694B90` | `247CC67A` |
| 10 | `B1F347BA464F` | `62BC9C22` | `247CC67A` | `B7D5D7B2` |
| 11 | `215FD3DED386` | `E104FA02` | `B7D5D7B2` | `C5783C78` |
| 12 | `7571F59467E9` | `C268CFEA` | `C5783C78` | `75BD1858` |
| 13 | `97C5D1FABA41` | `DDBB2922` | `75BD1858` | `18C3155A` |
| 14 | `5F43B7F2E73A` | `B7318E55` | `18C3155A` | `C28C960D` |
| 15 | `BF918D3D3F0A` | `5B81276E` | `C28C960D` | `43423234` |
| 16 | `CB3D8B0E17F5` | `C8C04F98` | `43423234` | `0A4CD995` |

## Other single-block vectors (hex, first byte most significant)

| Key | Plaintext | Ciphertext | Note |
|---|---|---|---|
| `0E329232EA6D0D73` | `8787878787878787` | `0000000000000000` | classic published vector |
| `0101010101010101` | `8000000000000000` | `95F8A5E5DD31D900` | published known-answer vector (single plaintext bit set) |
| `133457799BBCDFF1` | `0000000000000000` | `948A43F98A834F7E` | computed with the reference |
| `133457799BBCDFF1` | `FFFFFFFFFFFFFFFF` | `5A3DB304D64924FD` | computed with the reference |

## Key file encodings of the same key (the key file format is NOT confirmed by the assignment)

| Format | File content | File size |
|---|---|---|
| raw bytes | `13 34 57 79 9B BC DF F1` (8 bytes) | 8 |
| hex text | `133457799BBCDFF1` | 16 (17 with LF, 18 with CRLF) |

## Multi-block ECB example

Plaintext file, 24 bytes (3 blocks): `0123456789ABCDEF` `0123456789ABCDEF` `0000000000000000`.
Key `133457799BBCDFF1`. Expected ciphertext file, 24 bytes:
`85E813540F0AB405` `85E813540F0AB405` `948A43F98A834F7E`.

Equal plaintext blocks give equal ciphertext blocks in ECB, a quick check that blocks are independent.

## Other checks that catch common mistakes
- Output file has exactly the same size as the input file.
- Encrypt then decrypt returns the original file byte for byte.
- A zero-byte input produces a zero-byte output and exit code 0.
- Flipping 1 plaintext bit changes about half of the 64 ciphertext bits (avalanche).
- If every output is wrong but the algorithm looks right, suspect byte order (build the 64-bit number with shifts, first byte most significant) or text-mode file opening.
