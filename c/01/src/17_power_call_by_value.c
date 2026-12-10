#include <stdio.h>

int power(int base, int n);

/* test power function */
int main(void)
{
    int n = 3;

    printf("%d\n", power(2, n)); /* 8 */
    printf("%d\n", n);           /* 3: n of main is unchanged */

    return 0;
}

/* power: raise base to n-th power; n >= 0; version 2 */
int power(int base, int n)
{
    int p;

    for (p = 1; n > 0; --n) /* n is a private copy of the argument */
        p = p * base;

    return p;
}
