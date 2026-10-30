# Assignment 1: Data Encryption Standard (CSE451 Computer & Network Security, Ain Shams University)

Source: the file `A1-DES-20261008.pdf` attached to the "DES Assignment" Notion page.

## Requirements (paraphrased from the PDF)

| Topic | Requirement |
|---|---|
| Team size | up to 5 members |
| Language | implement DES in C |
| Supplementary material | Wikipedia "DES supplementary material" (the standard tables) |
| Build command | `gcc -O3 studentID.c -o studentID` |
| Submission | one C source file; no external libraries or headers needed |
| Usage (encrypt) | `studentID.EXE "e" key plaintext ciphertext` |
| Usage (decrypt) | `studentID.EXE "d" key ciphertext plaintext` |
| Arguments | key, plaintext and ciphertext are all filenames; use `fopen`, `fread`, `fwrite`, `fclose` |
| Mode | ECB: divide plaintext and ciphertext files into blocks and encode each block separately with the same key |
| Size assumption | message size is divisible by 8 bytes; no padding needed |
| main signature | `int main(int argc, char **argv)` |
| Speed | measured by encrypting and decrypting a large message; the provided size is always a multiple of the block size, so no padding techniques |
| Header comment | names and IDs of all team members in a comment at the start of the file |

## Grading (out of 10)

| Marks | Case |
|---|---|
| 5 | compile error |
| 7 | runtime error or wrong command line |
| 8 | wrong output |
| 10 | correct output |

## What the PDF does not say
- The content format of the key file (8 raw bytes or 16 hex characters). It only says the key is a filename.
- Whether parity bits must be checked.
- What to do with a file whose size is not a multiple of 8 (it says this does not happen).

## Course context
- Lecture 3 "Block Ciphers and the Data Encryption Standard" by Dr. Mohamed Sobh (Stallings, Cryptography and Network Security, Chapter 3): Feistel cipher, DES structure, permutations, S-boxes, key schedule, avalanche effect, strength of DES, and practical topics (padding, bitwise operations, efficient permutation, efficient S-box implementation, compatibility with standard DES).
- The course notes page in the user's Notion mentions separate DES and AES projects with rules; check it for any rules not in the PDF.
