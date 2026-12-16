// the same work in C
#include <stdint.h>
#include <stdio.h>

#define SLOT 64
#define REPS 40000

static uint8_t g_buf[16384];
static int64_t g_len[256];

static uint32_t fold(const uint8_t *p, int64_t n) {
  uint32_t total = 0;
  for (int64_t i = 0; i < n; i += 2) {
    total += ((uint32_t)p[i] << 8) | (uint32_t)p[i + 1];
  }
  total = (total & 0xffff) + (total >> 16);
  total = (total & 0xffff) + (total >> 16);
  return total ^ 0xffff;
}

static void fill(void) {
  uint32_t seed = 12345;
  for (int k = 0; k < 256; k++) {
    uint8_t *p = &g_buf[k * SLOT];
    int64_t words = 5 + (k % 11);
    int64_t size = words * 4;
    for (int64_t b = 0; b < size; b++) {
      seed = seed * 1664525u + 1013904223u;
      p[b] = (uint8_t)(seed >> 24);
    }
    p[0] = (uint8_t)(0x40 + words);
    p[2] = (uint8_t)(size >> 8);
    p[3] = (uint8_t)size;
    p[10] = 0;
    p[11] = 0;
    uint32_t sum = fold(p, size);
    p[10] = (uint8_t)(sum >> 8);
    p[11] = (uint8_t)sum;
    if (k % 8 == 3) {
      p[0] = (uint8_t)(0x50 + words);
    }
    if (k % 8 == 6) {
      p[12] ^= 1;
    }
    g_len[k] = size;
  }
}

static uint32_t hops_hand(const uint8_t *p, int64_t n) {
  if (n < 20) {
    return 0;
  }
  uint32_t first = p[0];
  if ((first >> 4) != 4) {
    return 0;
  }
  int64_t ihl = (int64_t)(first & 15) * 4;
  if (ihl < 20) {
    return 0;
  }
  int64_t length = ((int64_t)p[2] << 8) | (int64_t)p[3];
  if (length < ihl || length > n) {
    return 0;
  }
  if (fold(p, ihl) != 0) {
    return 0;
  }
  return p[8];
}

int main(void) {
  fill();
  uint64_t total = 0;
  for (int rep = 0; rep < REPS; rep++) {
    for (int k = 0; k < 256; k++) {
      total += hops_hand(&g_buf[k * SLOT], g_len[k]);
    }
  }
  printf("%llu\n", (unsigned long long)total);
  return 0;
}
