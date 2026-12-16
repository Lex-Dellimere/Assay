# the int guard holds the numbers from -2^63 up to the largest float below 2^63
fn keep(n: int) -> int { n }

assert(keep(9223372036854774784) == 9223372036854774784, "Expected the greatest int to pass")
assert(keep(-9223372036854775808) == -9223372036854775808, "Expected the least int to pass")
assert(keep(9223372036854773760) == 9223372036854773760, "Expected the int below the greatest")
assert(keep(-9223372036854774784) == -9223372036854774784, "Expected the int above the least")
assert(keep(0) == 0 and keep(9007199254740993) == 9007199254740992, "Expected small ints to pass")
