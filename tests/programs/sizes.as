# a size taken from an earlier field is checked on encode and decode, and the type has no fixed size

let bytes = import "bytes"

type head = { kind: u8, length: u16 } big
type frame = { head: head, body: bytes(head.length), tail: u8 }
let one = frame { head: head { kind: 1, length: 3 }, body: "abc", tail: 9 }
assert(frame.size == nil and frame.min_size == 4, "expected only the fixed part to have a size")
assert(bytes.hex(frame.encode(one)) == "01000361626309", "expected the body between head and tail")
assert(frame.decode(frame.encode(one)) == one, "expected the frame to round trip")

fn reason(f, text) { try f(text) catch e { e.data } }
assert(reason(frame.decode, "\x01\x00\x03abc") == "size", "expected a short text to fail")
assert(reason(frame.decode, "\x01\x00\x03abc\x09\x00") == "size", "expected a long text to fail")
assert(reason(frame.decode, "\x01\xff\xffabc\x09") == "size", "expected a size past the text")
assert(reason(frame.decode, "") == "size", "expected empty text to fail")

let empty = frame { head: head { kind: 0, length: 0 }, body: "", tail: 1 }
assert(frame.decode(frame.encode(empty)) == empty, "expected an empty body to round trip")

type point = { x: i16, y: i16 }
type shape = { count: u8, points: [point; count], id: u8 } big
let s = shape { count: 2, points: [point { x: 1, y: -2 }, point { x: 3, y: 4 }], id: 7 }
assert(shape.min_size == 2, "expected the fixed part of the shape")
assert(bytes.hex(shape.encode(s)) == "020001fffe0003000407", "expected the items to take the order")
assert(shape.decode(shape.encode(s)) == s, "expected the items to round trip")
assert(reason(shape.decode, "\x03\x00\x01\x00\x02\x07") == "size", "expected a count past the text")

type words = { count: u8, items: [u16; count * 2 - 2] } little
let w = words { count: 2, items: [258, 3] }
assert(bytes.hex(words.encode(w)) == "0202010300", "expected an expression over the count")
assert(words.decode("\x01") == words { count: 1, items: [] }, "expected no items for 0")
assert(reason(words.decode, "\x00") == "size", "expected a negative size to fail")

type packed = { flags: u4, count: u4, data: bytes((count & 3) + 1), end: u8 }
let q = packed { flags: 1, count: 6, data: "xyz", end: 0 }
assert(bytes.hex(packed.encode(q)) == "1678797a00", "expected the size from a bit field")
assert(packed.decode(packed.encode(q)) == q, "expected the bit field and the data to round trip")

type two = { a: u8, x: bytes(a), b: u8, y: bytes(b) }
let t = two { a: 1, x: "p", b: 2, y: "qr" }
assert(bytes.hex(two.encode(t)) == "0170027172", "expected each size to follow its field")
assert(two.decode(two.encode(t)) == t and two.min_size == 2, "expected two sizes to round trip")

type outer = { seq: u8, inner: two, last: u8 }
let o = outer { seq: 5, inner: t, last: 6 }
assert(bytes.hex(outer.encode(o)) == "05017002717206", "expected a sized record to lie inline")
assert(outer.decode(outer.encode(o)) == o and outer.size == nil, "expected it to round trip")
