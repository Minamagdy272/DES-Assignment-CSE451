# Roles: what each person owns

This page maps each teammate to their own development files and lists the exact work those files contain. The three `.c` files are separate so everyone can work in parallel. They are combined into the one required `studentID.c` submission after the parts are ready.

## Who is who

| Role | Name | Student ID | Development files | Owns |
|---|---|---|---|---|
| Person 1 | ____ | ____ | `src/key.c`, contract in `src/key.h` | Key file loading and 16-subkey key schedule |
| Person 2 | ____ | ____ | `src/des.c`, contract in `src/des.h` | DES transformation of one 64-bit block |
| Person 3 | ____ | ____ | `src/main.c`; `submission/team_header.txt`; integration of generated `submission/studentID.c` | Command line, decryption key order, file processing, integration and submission |

The names and IDs are not filled in yet. Each person should edit their own `.c` file. Coordinate before changing a shared header or function contract.

## Person 1: key loader and key schedule

### Files

| File | What Person 1 should do there |
|---|---|
| `src/key.c` | Implement `key_load`, `key_make_subkeys`, their `static` helpers, and the PC1, PC2, and round-shift tables. |
| `src/key.h` | Maintain the declarations for `key_load` and `key_make_subkeys`. Coordinate any contract change with Persons 2 and 3 before editing. |

### Exact work

- `key_load` opens the key filename in binary mode and returns 0 on success or a non-zero error code. The assignment does not specify the key encoding; until confirmed, the project plan is to accept either exactly 8 raw bytes or 16 hexadecimal characters (optional trailing whitespace), and reject other content.
- Convert the loaded key to a `uint64_t` with the first file byte as the most significant byte. Do not check parity bits; PC1 drops them.
- `key_make_subkeys` applies PC1, splits the 56-bit result into two 28-bit halves, rotates each half according to the 16-round shift schedule, applies PC2, and stores K1 through K16 in `subkeys[0]` through `subkeys[15]`.
- Do not read the plaintext/ciphertext files, process DES data blocks, or reverse subkeys for decryption.

### Handoff and self-check targets

- Hand Person 3 a working `key_load` and `key_make_subkeys` using the shared declarations in `src/key.h`.
- For key `133457799BBCDFF1`, the first subkey should be `1B02EFFC7072` and the last should be `CB3D8B0E17F5`.
- Handle missing, empty, malformed, or unreadable key files by returning an error instead of crashing.

## Person 2: DES core

### Files

| File | What Person 2 should do there |
|---|---|
| `src/des.c` | Implement `des_block`, its `static` helpers, and the IP, IP-1, E, P, and S-box tables. |
| `src/des.h` | Maintain the declaration for `des_block`. Coordinate any contract change with Persons 1 and 3 before editing. |

### Exact work

- Implement one block transformation: initial permutation IP; split into L and R; 16 Feistel rounds using E expansion, XOR with the supplied subkey, S-boxes, P permutation, and the half swap; then the final swap and IP-1.
- Use `subkeys` exactly in the order received. `des_block` must not know whether the caller is encrypting or decrypting and must not access files.
- Use DES bit numbering: bit 1 is the leftmost/most significant bit. Keep tables and helpers `static`, and use the `des_` prefix for helpers.
- First produce a clear correct implementation. The speed pass comes after correctness and should preserve the output.

### Handoff and self-check targets

- Hand Person 3 `des_block(uint64_t block, const uint64_t subkeys[16])` as declared in `src/des.h`.
- With the subkeys for key `133457799BBCDFF1`, block `0123456789ABCDEF` should become `85E813540F0AB405`.
- The same function should decrypt when Person 3 passes the 16 subkeys in reverse order.

## Person 3: command line, files, and integration

### Files

| File | What Person 3 should do there |
|---|---|
| `src/main.c` | Implement `main`, command-line validation, binary file handling, ECB chunk/block loop, byte/block conversion, error handling, and decryption key reversal. |
| `submission/team_header.txt` | Fill in every team member's real name and student ID for the required comment at the top of the submitted C file. |
| `submission/studentID.c` | Treat as generated output. Regenerate it from the three development files for submission; do not hand-edit it. |
| `tools/merge.py` | Optional local merge helper only. It is not part of the DES program or the submitted C source. |

### Exact work in `src/main.c`

1. Require `argc == 5` and mode `e` or `d`; print usage to stderr and return non-zero for invalid arguments.
2. Call `key_load(argv[2], &key)` and then `key_make_subkeys(key, subkeys)` once per run.
3. For mode `d`, reverse the 16 subkeys once so `des_block` receives K16 first. Decryption is not a separate block algorithm; it uses the same `des_block` function with reversed subkeys.
4. Open `argv[3]` for input with `"rb"` and `argv[4]` for output with `"wb"`. In both modes those are the input and output filenames, respectively.
5. Read in large chunks whose sizes are multiples of 8. For each 8-byte block, construct a `uint64_t` with shifts (first byte most significant), call `des_block`, and write the result bytes back in the same order. Write each processed chunk rather than doing file I/O for every block.
6. Do not add padding or use an IV; ECB processes each block independently. The assignment states that file sizes are multiples of 8.
7. Report failures to stderr, close opened files on errors, check short writes, and return an appropriate exit status. Do not print program output to stdout.

### Handoff and self-check targets

- Integrate the functions declared in `src/key.h` and `src/des.h`; do not duplicate their implementations in `main.c`.
- Generate `submission/studentID.c` after integrating the three files. The submission remains one C source file and uses the required `gcc -O3 studentID.c -o studentID` build command (from the directory containing the generated file).
- Replace `studentID` and the team header placeholders when the actual submission identity is confirmed.

## Shared contract and file flow

| Function | Owner | Input | Output |
|---|---|---|---|
| `key_load(const char *filename, uint64_t *key)` | Person 1 | Key filename | 0 on success and the 64-bit key through `*key` |
| `key_make_subkeys(uint64_t key, uint64_t subkeys[16])` | Person 1 | 64-bit key | K1..K16, with K1 at index 0 |
| `des_block(uint64_t block, const uint64_t subkeys[16])` | Person 2 | One block and 16 subkeys in the desired order | Transformed 64-bit block |

```text
Person 3: src/main.c
  key filename -> Person 1: key_load -> key -> key_make_subkeys -> 16 subkeys
  input file -> 8-byte blocks -> Person 2: des_block -> output file
  for decrypt, Person 3 reverses the 16 subkeys before processing blocks
```

## Related pages

[Team Split: who builds what (3 persons)](https://app.notion.com/p/Team-Split-who-builds-what-3-persons-40883847c0d781499930c02089a51254?pvs=21)
