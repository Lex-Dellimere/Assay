# types made of bits and wrap
type u24 = bits(24) unsigned
type i12 = bits(12) signed
type color = { r: u8, g: u8, b: u8, depth: u24 } big

fn mix(a: u8, b: u8) -> u8 { u8.wrap(a + b) }

assert(mix(200, 100) == 44, "Expected u8 to wrap at 256")
assert(i12.wrap(2048) == -2048 and i12.wrap(-2049) == 2047, "Expected i12 to wrap both ways")
assert(u24.wrap(-1) == 16777215, "Expected -1 to wrap to the top of u24")
assert(f32.wrap(0.1) != 0.1, "Expected f32 to round")
assert(color.size == 6, "Expected three bytes and a u24")
let packed = color.encode(color { r: 1, g: 2, b: 3, depth: 65536 })
assert(color.decode(packed).depth == 65536, "Expected a u24 to come back")
