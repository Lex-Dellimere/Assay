# every type with a layout is proved before the run: decode(encode(v)) == v, and hostile bytes never fault

type kind = u8 where it < 4
type flags = { a: u1, b: u3, c: u4 }
type header = { flags: flags, kind: kind, size: u16, gain: f32, delta: i16 } big
type wide = { p: u8, q: u8, r: u8, s: i8, t: u16, u: i32, v: f64 } little
type shell = { inner: header, tail: wide } big

fn double(n: u8) -> num { n * 2 }
assert(double(5) == 10, "expected a function beside the types to run")
assert(shell.size == 28 and wide.size == 18 and flags.size == 1, "expected the sizes")

type unit = { count: u8, tag: u8 }
type log = { head: unit, body: bytes(head.count), points: [flags; head.tag], end: u8 } big
assert(log.size == nil and log.min_size == 3, "expected sizes to leave the type with no size")
