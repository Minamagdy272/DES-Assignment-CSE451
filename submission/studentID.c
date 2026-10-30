/*
 * CSE451 Computer & Network Security - Assignment 1: DES (ECB mode)
 * Team members (replace placeholders with the names and IDs required by the assignment):
 *   1. <name> <ID> - Person 1: key loader and key schedule
 *   2. <name> <ID> - Person 2: DES core
 *   3. <name> <ID> - Person 3: main, command line, and file I/O
 */

/* ===== src/key.c ===== */
#include <stdio.h>
#include <stdint.h>


/* Person 1 owns PC1, PC2, the shift schedule, key loading, and subkeys. */

int key_load(const char *filename, uint64_t *key)
{
    (void)filename;
    (void)key;
    /* TODO (Person 1): implement the confirmed key file format. */
    return 1;
}

void key_make_subkeys(uint64_t key, uint64_t subkeys[16])
{
    (void)key;
    (void)subkeys;
    /* TODO (Person 1): PC1, split C0/D0, rotate, PC2, store K1..K16. */
}

/* ===== src/des.c ===== */
#include <stdint.h>


/* Person 2 owns IP, E, S-boxes, P, the 16 rounds, final swap, and IP-1. */

uint64_t des_block(uint64_t block, const uint64_t subkeys[16])
{
    (void)subkeys;
    /* TODO (Person 2): implement the DES transform for one block. */
    return block;
}

/* ===== src/main.c ===== */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>


/* Person 3 owns command-line handling, decryption key reversal, file I/O,
 * ECB block iteration, byte/block conversion, and integration. */

int main(int argc, char **argv)
{
    (void)argc;
    (void)argv;
    /* TODO (Person 3): validate args; load key; make/reverse subkeys;
     * process input in binary chunks; report errors on stderr. */
    fprintf(stderr, "not implemented yet\n");
    return 1;
}
