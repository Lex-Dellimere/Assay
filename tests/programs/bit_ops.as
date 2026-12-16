# bitwise operators each do their own job

assert((6 & 3) == 2, "Expected and")
assert((6 | 3) == 7, "Expected or")
assert((6 ^ 3) == 5, "Expected xor")
assert((1 << 4) == 16, "Expected shift left")
assert((256 >> 2) == 64, "Expected shift right")
assert((-8 >> 1) == -4, "Expected an arithmetic shift right")
assert(~0 == -1, "Expected not")
assert(~5 == -6, "Expected not of 5")
assert(0xFF == 255, "Expected hex digits")
assert(0xAB == 171, "Expected mixed hex digits")
assert(0b11 == 3, "Expected binary")
assert((0xF0 | 0x0F) == 255, "Expected or over hex")

let wide = 4294967295
let low = -2147483648
assert(wide & 255 == 255 and wide == 0xFFFFFFFF + 4294967296, "Expected the top of the range")
assert((wide | 0) == -1 and (wide ^ wide) == 0, "Expected a number above 2^31 to read as 32 bits")
assert((low | 0) == low and (low >> 31) == -1, "Expected the bottom of the range")
assert(~wide == 0 and ~low == 2147483647, "Expected not over both ends of the range")
assert((1 << 31) == low and (1 << 32) == 0 and (1 << 0) == 1, "Expected shifts of 0 to 32")
assert((-8 >> 32) == -1 and (8 >> 32) == 0 and (-1 >> 31) == -1, "Expected a shift of 32 to fill")
assert((-0.0 | 0) == 0 and (5 & -0.0) == 0, "Expected a zero with a sign to be 0")
