# a choice gives values to its alternatives and lies in bytes as the type it says
use bytes

type kind = ping: 1 | pong: 2 | data: 3 as u8
type head = { kind: kind, n: u16 } big

assert(ping == 1 and pong == 2 and data == 3, "expected each alternative to be a constant")
assert(kind.size == 1 and head.size == 3, "expected a choice to take the size of its type")

let h = head { kind: pong, n: 7 }
assert(bytes.hex_encode(head.encode(h)) == "020007", "expected the number of the alternative")
assert(head.decode("\x03\x00\x09") == head { kind: data, n: 9 }, "expected an alternative back")

fn reason(f: fn, text: any) -> any { try f(text) catch e { e.data } }
assert(reason(head.decode, "\x04\x00\x09") == "range", "expected a number with no alternative")
assert(reason(head.decode, "\x00\x00\x09") == "range", "expected zero to fail")

type level = low: -1 | high: 1000 as i16
type reading = { level: level } big
assert(
    bytes.hex_encode(reading.encode(reading { level: low })) == "ffff",
    "expected a signed alternative"
)
assert(reading.decode("\x03\xe8") == reading { level: high }, "expected a wide alternative")

type size = one: 1 | huge: 4000000000 as u32
type measure = { size: size } big
assert(measure.decode("\xee\x6b\x28\x00") == measure { size: huge }, "expected a large alternative")

type digit = u8 where it < 10
type pip = lo: 1 | hi: 9 as digit
assert(lo + hi == 10, "expected numbers that pass the test of the type")
