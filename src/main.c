#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

#include "key.h"
#include "des.h"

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
