# a type name gives its description: size, fields, encode and decode
use bytes

type header = { version: u4, flags: u4, kind: u8, size: u16, gain: f32 } big
assert(header.size == 8, "expected the size in bytes")
assert(header.fields == ["version", "flags", "kind", "size", "gain"], "expected the field names")

let h = header { version: 15, flags: 1, kind: 3, size: 513, gain: 0.5 }
let wire = header.encode(h)
assert(
    bytes.hex_encode(wire) == "f10302013f000000",
    "expected bit fields from the high bit, then big endian"
)
assert(header.decode(wire) == h, "expected the bytes to decode to the record")

type pair = { a: u16, b: u16 little, c: i32 } big
let p = pair { a: 258, b: 258, c: -2 }
assert(bytes.hex_encode(pair.encode(p)) == "01020201fffffffe", "expected the order of each field")
assert(pair.decode(pair.encode(p)) == p, "expected a mixed record to round trip")

type tail = { a: u8, b: u16 }
type nest = { x: tail, y: u8 } little
let n = nest { x: tail { a: 1, b: 2 }, y: 3 }
assert(
    bytes.hex_encode(nest.encode(n)) == "01020003",
    "expected a nested record to take its parent's order"
)
assert(nest.decode(nest.encode(n)) == n, "expected a nested record to round trip")

assert(u8.size == 1 and u16.size == nil, "expected sizes of leaves")
assert(
    u8.encode(7) == "\x07" and i8.decode("\xff") == -1,
    "expected a one byte type to stand alone"
)

fn reason(f: fn, text: any) -> any { try f(text) catch e { e.data } }
assert(reason(header.decode, "ab") == "size", "expected a failure for text of the wrong size")
assert(reason(header.decode, "") == "size", "expected a failure for empty text")
assert(reason(header.decode, "\x00\x00\x00\x00\x7f\xc0\x00\x00") == "range", "expected nan to fail")

type kind = u8 where it < 4
type frame = { kind: kind, n: u8 }
assert(frame.encode(frame { kind: 3, n: 1 }) == "\x03\x01", "expected a narrowed field to encode")
assert(frame.decode("\x02\x09") == frame { kind: 2, n: 9 }, "expected a narrowed field to decode")
assert(
    reason(frame.decode, "\x09\x01") == "range",
    "expected a failure for a field that breaks its type"
)
assert(kind.encode(2) == "\x02" and kind.decode("\x03") == 3, "expected a narrowed type to encode")

type part = { a: u16, b: u8 }
type whole = { x: part little, y: part, z: u16 } big
let w = whole { x: part { a: 1, b: 2 }, y: part { a: 1, b: 2 }, z: 3 }
assert(
    bytes.hex_encode(whole.encode(w)) == "0100020001020003",
    "expected a field to override the order it inherits"
)
assert(whole.decode(whole.encode(w)) == w, "expected parts of both orders to round trip")

type nibbles = { hi: u4, lo: u4 }
type pair_of = { f: nibbles, g: nibbles, h: u8 }
let np = pair_of { f: nibbles { hi: 1, lo: 2 }, g: nibbles { hi: 3, lo: 4 }, h: 5 }
assert(pair_of.size == 3, "expected the nibbles to fill whole bytes")
assert(bytes.hex_encode(pair_of.encode(np)) == "123405", "expected whole bytes inline")
assert(pair_of.decode("\x12\x34\x05") == np, "expected inline parts to decode")
