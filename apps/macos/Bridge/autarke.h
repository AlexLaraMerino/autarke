#ifndef AUTARKE_H
#define AUTARKE_H
#include <stdint.h>
#include <stddef.h>
typedef struct { uint8_t *data; size_t length; } AutarkeBuffer;
/* Operations 1..7: mnemonic, operational keys, password, seal, open, random, domain.
   Borrowed buffers remain valid for the call. Results are owned and freed once.
   No PRK, trace, diagnostic or network operation exists. */
int32_t autarke_call(uint32_t operation, const uint8_t *input, size_t input_len,
                     const uint8_t *key, size_t key_len, AutarkeBuffer *out);
void autarke_buffer_free(AutarkeBuffer buffer);
#endif
