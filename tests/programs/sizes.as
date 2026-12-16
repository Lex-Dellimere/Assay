# a size taken from an earlier field is checked on encode and decode, and the type has no fixed size
use bytes

type head = { kind: u8, length: u16 } big
type frame = { head: head, body: bytes(head.length), tail: u8 }
let one = frame { head: head { kind: 1, length: 3 }, body: "abc", tail: 9 }
assert(frame.size == nil and frame.min_size == 4, "expected only the fixed part to have a size")
assert(
    bytes.hex_encode(frame.encode(one)) == "01000361626309",
    "expected the body between head and tail"
)
assert(frame.decode(frame.encode(one)) == one, "expected the frame to round trip")

fn reason(f: fn, text: any) -> any { try f(text) catch e { e.data } }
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
assert(
    bytes.hex_encode(shape.encode(s)) == "020001fffe0003000407",
    "expected the items to take the order"
)
assert(shape.decode(shape.encode(s)) == s, "expected the items to round trip")
assert(reason(shape.decode, "\x03\x00\x01\x00\x02\x07") == "size", "expected a count past the text")

type words = { count: u8, items: [u16; count * 2 - 2] } little
let w = words { count: 2, items: [258, 3] }
assert(bytes.hex_encode(words.encode(w)) == "0202010300", "expected an expression over the count")
assert(words.decode("\x01") == words { count: 1, items: [] }, "expected no items for 0")
assert(reason(words.decode, "\x00") == "size", "expected a negative size to fail")

type packed = { flags: u4, count: u4, data: bytes((count & 3) + 1), end: u8 }
let q = packed { flags: 1, count: 6, data: "xyz", end: 0 }
assert(bytes.hex_encode(packed.encode(q)) == "1678797a00", "expected the size from a bit field")
assert(packed.decode(packed.encode(q)) == q, "expected the bit field and the data to round trip")

type two = { a: u8, x: bytes(a), b: u8, y: bytes(b) }
let t = two { a: 1, x: "p", b: 2, y: "qr" }
assert(bytes.hex_encode(two.encode(t)) == "0170027172", "expected each size to follow its field")
assert(two.decode(two.encode(t)) == t and two.min_size == 2, "expected two sizes to round trip")

type outer = { seq: u8, inner: two, last: u8 }
let o = outer { seq: 5, inner: t, last: 6 }
assert(
    bytes.hex_encode(outer.encode(o)) == "05017002717206",
    "expected a sized record to lie inline"
)
assert(outer.decode(outer.encode(o)) == o and outer.size == nil, "expected it to round trip")

let stream = frame.encode(one) + frame.encode(empty) + frame.encode(one)
var at = 0
var seen = []
for at < len(stream) {
    let step = frame.decode_at(stream, at)
    seen.push(step[0].head.length)
    at = step[1]
}
assert(seen == [3, 0, 3] and at == len(stream), "expected three frames read one after another")
assert(u8.decode_at("\x01\x02", 1) == [2, 2], "expected a leaf to give value and next")
assert(
    try frame.decode_at(stream, len(stream)) catch e { e.data } == "size",
    "expected a read at the end of the text to fail"
)

type small = u8 where it < 4
type pair = { a: small, b: small }
assert(pair.decode_at("\x01\x02\x09", 0) == [pair { a: 1, b: 2 }, 2], "expected a read of two")
assert(
    try pair.decode_at("\x01\x09\x09", 0) catch e { e.data } == "range",
    "expected the test of the type to apply to a partial read"
)

type list = { n: u8, items: [u16; n], m: u8, tail: bytes(m) } big
assert(list.decode("\x00\x00") == list { n: 0, items: [], m: 0, tail: "" }, "expected sizes of 0")
assert(reason(list.decode, "\x01\x00\x01") == "size", "expected too few bytes left")
assert(reason(list.decode, "\x02\x00\x01\x00") == "size", "expected a count past the bytes")
assert(reason(list.decode, "\xff\x00\x00") == "size", "expected the greatest count to fail")
assert(reason(list.decode, "\x00\xff\x00") == "size", "expected the greatest length to fail")
assert(reason(list.decode, "\x00\x05abcd") == "size", "expected a length of one more than is left")

type shifted = { count: u8, data: bytes(1 << count) }
let sh = shifted { count: 2, data: "abcd" }
assert(shifted.decode(shifted.encode(sh)) == sh, "expected a size from a shift")
assert(reason(shifted.decode, "\x21" + "x".repeat(64)) == "size", "expected a big shift to fail")
