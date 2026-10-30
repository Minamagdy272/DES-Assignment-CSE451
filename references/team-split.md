# Team split (3 persons) and details per role

One C file, three owners. The parts meet at three function calls only.

```
main (Person 3) --key file name--> key_load (Person 1) --> 64-bit key
main --key--> key_make_subkeys (Person 1) --> subkeys[16]
main --block, subkeys--> des_block (Person 2) --> new block      (repeated for every 8-byte block)
```

## Shared agreements
| Topic | Agreement |
|---|---|
| Number type | `uint64_t` for block, key and each 48-bit subkey (low 48 bits) |
| Byte order | first byte = most significant byte; `01 23 45 67 89 AB CD EF` = `0x0123456789ABCDEF` |
| Subkey array | 16 entries, index 0 = K1 |
| Decryption | same function, subkeys reversed once by Person 3 |
| Names | Person 1 `key_*`, Person 2 `des_*`; helpers and tables `static` |
| Headers | standard C only |
| Final file | header comment with all names and IDs, then Person 1, Person 2, Person 3 code, `main` last. Person 3 merges (suggestion) |

## Person 1: key loader and key schedule
- `key_load`: open with `"rb"`. Size exactly 8 means raw key. Otherwise strip trailing whitespace (spaces, CR, LF); exactly 16 hex digits means hex text; else return non-zero. Never crash on a missing or empty file. Do not check parity.
- `key_make_subkeys`: PC1 (64 to 56, parity dropped), split C0 and D0 (28 bits), for rounds 1 to 16 rotate left by 1,1,2,2,2,2,2,2,1,2,2,2,2,2,2,1, join and apply PC2 (56 to 48), store at index round minus 1. Runs once, speed does not matter.
- Check: key `133457799BBCDFF1` gives K1 `1B02EFFC7072` and K16 `CB3D8B0E17F5`.

## Person 2: DES core
- `des_block(block, subkeys)`: IP; split L0 and R0; 16 times: E (32 to 48), XOR subkey, 8 S-boxes (48 to 32), P, XOR with L, swap; final swap (R16 then L16); IP-1.
- Owns IP, IP-1, E, P and S1 to S8 (IP and IP-1 were assigned to Person 2 as a clarification of the original split).
- Knows nothing about files or encrypt versus decrypt.
- Speed matters most here (runs once per 8 bytes). First make it correct, then optimize with ideas from the lecture: efficient permutation and efficient S-box implementation (for example precomputed lookup tables).
- Check: plaintext `0123456789ABCDEF` with key `133457799BBCDFF1` gives `85E813540F0AB405`.

## Person 3: main, command line, file I/O in ECB mode
Yes, Person 3 is responsible for dividing the file into 8-byte blocks. Persons 1 and 2 never see the data file.

Flow of `main`:
1. Check `argc == 5` and `argv[1]` is exactly `e` or `d`; otherwise usage line to stderr and return 1.
2. `key_load(argv[2], &key)`; on failure message to stderr, return 1.
3. `key_make_subkeys(key, subkeys)` once.
4. If mode is `d`, reverse the 16 subkeys (once).
5. Open `argv[3]` with `"rb"` and `argv[4]` with `"wb"`; on failure message, close what was opened, return 1.
6. Loop: `fread(buffer, 1, size, in)` with size a multiple of 8; `blocks = bytes / 8`; for each block convert 8 bytes to `uint64_t` with shifts (first byte on top), call `des_block`, convert back in place; one `fwrite(buffer, 1, blocks * 8, out)`; stop when `fread` returns 0.
7. Close both files, return 0.

Error table:
| Situation | Action |
|---|---|
| argc not 5 or bad mode | usage to stderr, return 1 |
| key file cannot be loaded | message, return 1 |
| input cannot be opened | message, return 1 |
| output cannot be created | message, close input, return 1 |
| fwrite short | message, close files, return 1 |
| empty input | empty output, return 0 |
| size not a multiple of 8 | warn on stderr, do not crash (team decides what to do with extra bytes) |

Do not: add padding, use text mode, call `fread`/`fwrite` per 8 bytes, print to stdout, recompute subkeys per block, chain blocks or use an IV.

Also owns: header comment with names and IDs, merging into `studentID.c`, checking `gcc -O3 studentID.c -o studentID` compiles.
