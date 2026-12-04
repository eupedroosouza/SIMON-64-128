#pragma once
#include <stdint.h>

/* Chave de 128 bits:
* master_key[127:96] -> k[3]
* master_key[95:64] -> k[2]
* master_key[63:32] -> k[1]
* master_key[31:0] -> k[0]
*
* k[0] é a primeira round key utilizada
* pelo algoritmo.
*/
typedef struct {
    uint32_t k[4];
} simon64_128_key_t;

void simon64_128_encrypt(uint32_t *x, uint32_t *y, simon64_128_key_t key);