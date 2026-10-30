#include <stdio.h>
#include <stdint.h>

#include "key.h"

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
