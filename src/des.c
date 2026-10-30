#include <stdint.h>

#include "des.h"

/* Person 2 owns IP, E, S-boxes, P, the 16 rounds, final swap, and IP-1. */

uint64_t des_block(uint64_t block, const uint64_t subkeys[16])
{
    (void)subkeys;
    /* TODO (Person 2): implement the DES transform for one block. */
    return block;
}
