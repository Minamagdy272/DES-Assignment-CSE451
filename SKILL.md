---
name: des-assignment-cse451
description: Team knowledge base for CSE451 Computer & Network Security (Ain Shams University) Assignment 1, implementing DES in C. ECB mode, one source file studentID.c, built with gcc -O3, run as `studentID e|d key input output` where key, input and output are filenames. Team of 3 - Person 1 key loader and key schedule, Person 2 DES core, Person 3 main and file I/O. Use this skill whenever the user mentions the DES assignment, CSE451, Dr. Mohamed Sobh's DES lecture, the "DES Assignment" Notion page, studentID.c, key_load, key_make_subkeys, des_block, the key file format, ECB file processing, test vectors for DES, or asks for help with any Person 1, 2 or 3 part, merging the parts, diagrams, or checking a DES implementation, even if they do not say "assignment".
---

# DES assignment (CSE451 A1): team base

This skill holds everything established so far about the assignment, so help stays consistent with the team's decisions. Read the section you need, then open the matching reference file for detail.

## 1. Facts from the assignment PDF (A1-DES-20261008.pdf)

- Implement DES in **C**, submitted as **one source file** `studentID.c`. Team size up to 5 (this team has 3).
- Build command: `gcc -O3 studentID.c -o studentID`. No external libraries or headers (standard C headers are fine).
- Usage: `studentID.EXE "e" key plaintext ciphertext` and `studentID.EXE "d" key ciphertext plaintext`. All three file arguments are **filenames**, accessed with `fopen`, `fread`, `fwrite`, `fclose`.
- **ECB** mode: cut the data into 8-byte blocks, encrypt each independently with the same key. File size is always a multiple of 8, so **no padding**.
- `main` must be declared `int main(int argc, char **argv)`.
- Speed is measured on a large message, so the program should be efficient.
- A comment at the very top of the file must list **names and IDs of all team members**.
- Grading: compile error 5, runtime error or wrong command line 7, wrong output 8, correct output 10 (out of 10). So never crash, and always compile cleanly.
- The assignment points to the Wikipedia page "DES supplementary material" for the tables.

Full text and notes: `references/assignment-spec.md`.

## 2. What is NOT decided (never invent these; say so and use the safe default)

| Open point | Safe default until confirmed |
|---|---|
| Key file content: 8 raw bytes or 16 hex characters as text? The PDF only says the key is a filename. | Person 1's loader accepts both: file size exactly 8 means raw; otherwise strip trailing whitespace and accept exactly 16 hex digits; anything else is an error. Ask the instructor or TA to confirm. |
| Parity bits of the key | Do not check them. PC1 drops them. |
| Input size not a multiple of 8 | The assignment says it never happens. Do not crash; warn on stderr. |
| Real student ID for the file and program name | Placeholder `studentID` |

## 3. Team split and the contract between the parts

| Person | Owns |
|---|---|
| 1 | key file loader and key schedule (PC1, shifts, PC2) |
| 2 | DES core: IP, 16 rounds (E, XOR, S-boxes, P, XOR with L, swap), final swap, IP-1 |
| 3 | `main`, command line, file I/O in ECB mode, byte/block conversion, merging into one file |

Proposed function contract (agree names first):

```c
int      key_load(const char *filename, uint64_t *key);            /* Person 1: 0 ok, non-zero error */
void     key_make_subkeys(uint64_t key, uint64_t subkeys[16]);     /* Person 1: subkeys[0] = K1 */
uint64_t des_block(uint64_t block, const uint64_t subkeys[16]);    /* Person 2: uses subkeys in the order given */
```

Shared agreements: `uint64_t` for block, key and each 48-bit subkey (low 48 bits); **first byte of a block is the most significant byte**; subkey index 0 is K1; decryption = same function with subkeys reversed (Person 3 reverses once before the loop); Person 1 prefixes names `key_`, Person 2 prefixes `des_`, helpers and tables are `static`; final file order is header comment, Person 1 code, Person 2 code, Person 3 code with `main` last.

Details of each role, what to do and what not to do: `references/team-split.md`.

## 4. Command line facts that make `main` small

A correct call has `argc == 5`. In both modes the **input is argv[3] and the output is argv[4]**; the mode only decides whether subkeys are used in order (e) or reversed (d). Open files with `"rb"` and `"wb"` (the `.EXE` suggests Windows, where text mode corrupts binary data). Read in big chunks (a buffer whose size is a multiple of 8, for example 64 KB to 1 MB) and process the 8-byte blocks inside it, then write the chunk with one `fwrite`. Never read or write 8 bytes at a time, never print to stdout, errors go to stderr, return 1 on errors and 0 on success.

## 5. Mistakes that cost the most (check for these first when a result is wrong)

1. **Byte order.** Copying 8 bytes straight into a `uint64_t` on a PC reverses them. Build the number with shifts, first byte on top, and convert back with shifts.
2. **Bit numbering.** DES bit 1 is the leftmost (most significant) bit. A table entry N means "input bit N counted from the left". In a W-bit value that is `(x >> (W - N)) & 1`.
3. **Text mode file I/O** instead of binary.
4. **Subkey order on decrypt**: K16 first. The final swap (R16 then L16) before IP-1 is what lets the same function decrypt.
5. **S-box indexing**: row = outer bits `b1 b6`, column = middle bits `b2 b3 b4 b5`.
6. **Recomputing subkeys per block** (slow) or doing file I/O per 8 bytes (very slow).
7. **Name clashes** when merging three parts into one file: keep helpers `static` and use the agreed prefixes.

## 6. Verified data you can rely on

- All DES tables as C arrays (IP, IP-1, E, P, PC1, PC2, shifts, S1 to S8): `references/des-tables.md`.
- Test vectors, including the worked example with all 16 subkeys and per-round L and R values, other published vectors, key file encodings and a multi-block ECB example: `references/test-vectors.md`.
- The worked example everywhere: key `133457799BBCDFF1`, plaintext `0123456789ABCDEF`, ciphertext `85E813540F0AB405`.

## 7. Tools in this skill

- `scripts/des_ref.py`: a slow but clear Python reference with the same command line as the assignment (`e`/`d key in out`). Use it as an oracle: run it and the C program on the same files and compare the outputs with `cmp`. `python scripts/des_ref.py selftest` checks the published vectors; `python scripts/des_ref.py vectors OUTDIR` writes key files (raw, hex, hex with LF and CRLF), sample plaintexts, empty file and expected ciphertexts.
- `assets/studentID_skeleton.c`: a compiling skeleton with the three sections, the agreed contract as stubs and TODO comments. It contains no DES logic.

## 8. Where the team's documentation lives

The Notion workspace has a "DES Assignment" page with sub-pages: step-by-step explanations 00 to 13 (one per DES step, lecture-style tables, live example), "Team Split", and "Diagrams" (workflow per person, connections, architecture). Page IDs and what each contains: `references/notion-map.md`. Fetch pages from Notion when the user needs the exact current text instead of relying on this summary.

## 9. How to help

- Match the help to the person asking: Person 1, 2 or 3 each have a different part. Ask which part if it is unclear.
- When the user shares code, check it against sections 4 and 5 and the test vectors; point to the likely cause and the relevant table or page rather than rewriting everything.
- Keep to the agreed contract and conventions. If a change to the contract is proposed, say which other persons it affects.
- State clearly what is confirmed (section 1) and what is not (section 2). Do not present the key file format as known.
- The user prefers visual explanations and straightforward implementations over theory-heavy approaches. Tables and small diagrams help; the Notion "Diagrams" page already has the workflow, connection and architecture diagrams.
- Testing was deferred to a later phase; when the team asks for it, start from `references/test-vectors.md` and `scripts/des_ref.py`.
