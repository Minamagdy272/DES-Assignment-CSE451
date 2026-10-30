#ifndef KEY_H
#define KEY_H

#include <stdint.h>

/* Person 1: returns 0 on success and stores the 64-bit key in *key. */
int key_load(const char *filename, uint64_t *key);

/* Person 1: fills subkeys[0..15] with K1..K16 (48 bits in each value). */
void key_make_subkeys(uint64_t key, uint64_t subkeys[16]);

#endif
