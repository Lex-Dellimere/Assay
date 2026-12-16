# bit operators over the ends of their range in fixed code
type count = u8 where it <= 32

fixed fn mix(x: u32, n: count) -> num { (x & 255) + (x >> n) + (1 << n) }

fixed fn low(x: i32) -> num { x >> 31 }

print(mix(4294967295, 32), mix(0x7FFFFFFF, 31), low(-2147483648), low(5))
print(~4294967295, 1 << 32, -8 >> 32, 4294967295 | 0, (1 << 31) ^ 1, 6 & 3)
