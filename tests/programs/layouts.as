# built in types hold a range of numbers, and a record of such types lies in bytes

fn top(n: u8) -> u8 { n }
assert(top(0) == 0 and top(255) == 255, "expected both ends of u8")

fn low(n: i8) -> i8 { n }
assert(low(-128) == -128 and low(127) == 127, "expected both ends of i8")

fn wide(n: u32) -> u32 { n }
assert(wide(4294967295) == 4294967295, "expected the end of u32")

fn signed(n: i32) -> i32 { n }
assert(signed(-2147483648) == -2147483648, "expected the start of i32")

fn single(x: f32) -> f32 { x }
assert(single(0.5) == 0.5 and single(-2.5) == -2.5, "expected f32 to hold what it can")

fn bits(x: u3) -> u3 { x }
assert(bits(7) == 7, "expected a bit field to hold its largest value")

type kind = u8 where it < 4
type header = { version: u4, flags: u4, kind: kind, size: u16 } big
let h = header { version: 15, flags: 0, kind: 3, size: 513 }
assert(h.version == 15 and h.kind == 3 and h.size == 513, "expected the fields to read")

type frame = { head: header, pos: f32, id: u32 } little
let f = frame { head: h, pos: 1.5, id: 70000 }
f.head.kind = 2
assert(f.head.kind == 2, "expected a nested field to change")

type crc = { sum: u16 little, tag: u8 } big
type mixed = { count: u16, inner: crc, last: i32 } little
let m = mixed { count: 1, inner: crc { sum: 2, tag: 3 }, last: -4 }
assert(m.inner.sum == 2, "expected fields with their own order")

type inner = { a: u16 }
type outer = { part: inner, b: u16 } big
let o = outer { part: inner { a: 1 }, b: 2 }
assert(o.b == 2, "expected a record to take the order it sits in")

type r = { x: u8, y: u8 } where it.x > 0
assert(r.decode(r.encode(r { x: 1, y: 2 })) == r { x: 1, y: 2 }, "Expected a tested record named r")
assert((try r.decode("\x00\x02") catch e { e.data }) == "range", "Expected the test on decode")
