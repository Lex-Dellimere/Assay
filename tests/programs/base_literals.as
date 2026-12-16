# hex and binary literals give integers

assert(0x7F == 127, "Expected 127")
assert(0b1010 == 10, "Expected 10")
assert(0x101 == 257, "Expected 257")
assert(0x0001 == 1, "Expected 1")
assert(0b0000000000000000000000000000000000001 == 1, "Expected 1")
