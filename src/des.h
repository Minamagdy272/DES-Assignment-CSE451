#ifndef DES_H
#define DES_H

#include <stdint.h>

/* Person 2: transforms one 64-bit block with subkeys in the supplied order. */
uint64_t des_block(uint64_t block, const uint64_t subkeys[16]);

#endif
