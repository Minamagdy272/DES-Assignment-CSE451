/*
 * CSE451 Computer & Network Security - Assignment 1: DES (ECB mode)
 *
 * Team members (REQUIRED by the assignment: names and IDs of everyone):
 *   1. <name>  <ID>   - Person 1: key loader and key schedule
 *   2. <name>  <ID>   - Person 2: DES core (des_block)
 *   3. <name>  <ID>   - Person 3: main, command line, file I/O
 *
 * Build: gcc -O3 studentID.c -o studentID
 * Usage: studentID e key plaintext ciphertext
 *        studentID d key ciphertext plaintext
 *
 * Agreements (see the Team Split page):
 *  - uint64_t for block, key and each 48-bit subkey (low 48 bits).
 *  - First byte of a block is the most significant byte.
 *  - subkeys[0] is K1, subkeys[15] is K16.
 *  - Decryption = same des_block with the subkeys in reverse order.
 *  - Keep helpers and tables static. Person 1 prefix key_, Person 2 prefix des_.
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>

/* ======================= PERSON 1: key loader and key schedule ======================= */
/* Tables to add: PC1, PC2, shift amounts (see references/des-tables.md). */

/* Reads the key file. Returns 0 on success (key stored in *key), non-zero on failure.
 * Until the key format is confirmed, accept both: exactly 8 raw bytes, or 16 hex digits
 * as text (trailing spaces, CR, LF ignored). Open with "rb". Must never crash. */
int key_load(const char *filename, uint64_t *key)
{
    (void)filename;
    (void)key;
    /* TODO (Person 1) */
    return 1;
}

/* Fills subkeys[0..15] with K1..K16 (48 bits each, in the low 48 bits). */
void key_make_subkeys(uint64_t key, uint64_t subkeys[16])
{
    (void)key;
    (void)subkeys;
    /* TODO (Person 1): PC1, split C0/D0, 16 x (rotate left, PC2) */
}

/* ======================= PERSON 2: DES core ======================= */
/* Tables to add: IP, IP-1 (FP), E, P, S1..S8 (see references/des-tables.md). */

/* Transforms one 64-bit block using the 16 subkeys in the order given.
 * Knows nothing about files or about encrypt versus decrypt. */
uint64_t des_block(uint64_t block, const uint64_t subkeys[16])
{
    (void)subkeys;
    /* TODO (Person 2): IP, split L/R, 16 rounds (E, XOR, S-boxes, P, XOR with L, swap),
     * final swap (R16 then L16), IP-1 */
    return block;
}

/* ======================= PERSON 3: main, command line, file I/O ======================= */

int main(int argc, char **argv)
{
    /* TODO (Person 3), in this order:
     * 1. argc must be 5 and argv[1] exactly "e" or "d", else usage to stderr, return 1.
     * 2. key_load(argv[2], &key); on failure message to stderr, return 1.
     * 3. key_make_subkeys(key, subkeys) once.
     * 4. If mode is 'd', reverse the 16 subkeys once.
     * 5. fopen(argv[3], "rb") and fopen(argv[4], "wb"); on failure message, close, return 1.
     * 6. Loop: fread a big chunk (multiple of 8 bytes); for each 8 bytes build a uint64_t with
     *    shifts (first byte on top), des_block, write back as 8 bytes; one fwrite per chunk.
     * 7. fclose both, return 0. Nothing on stdout; errors on stderr.
     */
    (void)argc;
    (void)argv;
    fprintf(stderr, "not implemented yet\n");
    return 1;
}
