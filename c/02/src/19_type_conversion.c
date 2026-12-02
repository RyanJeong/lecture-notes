#include <stdio.h>

int main(void)
{
    unsigned int u = 3000000000U; /* 3 billion */
    long l = -1L;
    int i = -1;

    /* int + unsigned int: `i` is converted to unsigned int */
    printf("i + 0U = %u\n", i + 0U); /* 4294967295 if int is 4 bytes */

    /* long vs unsigned int: the result depends on the data model
       LP64        (long: 8 bytes): `u` is converted to long    -> l < u
       ILP32/LLP64 (long: 4 bytes): both become unsigned long  -> l >= u */
    if (l < u)
        printf("l < u\n"); /* printed on LP64 (64-bit Linux, macOS) */
    else
        printf("l >= u\n"); /* printed on ILP32, LLP64 (64-bit Windows) */

    return 0;
}
