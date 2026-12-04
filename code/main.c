#include <assert.h>
#include <stdio.h>

#include "simon.h"

int main() {

   // Values from Simon Initial Paper B. Simon Test Vectors
   uint32_t x = 0x656b696c;
   uint32_t y = 0x20646e75;

   printf("Encrypt: %x %x\n", x, y);

   simon64_128_key_t key = {};
   key.k[3] = 0x1b1a1918;
   key.k[2] = 0x13121110;
   key.k[1] = 0x0b0a0908;
   key.k[0] = 0x03020100;
   printf("Key: %x %x %x %x\n", key.k[3], key.k[2], key.k[1], key.k[0]);

   simon64_128_encrypt(&x, &y, key);

   printf("Encrypted: %x %x\n", x, y);

   return 0;
}
