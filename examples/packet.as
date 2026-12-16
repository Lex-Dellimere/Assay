# a game packet is a record whose layout, encode and decode follow from its description
use bytes

type msg_kind = u8 where it < 4

type header = { version: u4, flags: u4, kind: msg_kind, seq: u16 } big

type move = { head: header, x: i16, y: i16 } big

type parsed = ok(move) | bad(str)

fn parse(raw: str) -> parsed {
    try ok(move.decode(raw)) catch e { bad(e.data) }
}

fn describe(m: move) -> str {
    "move to {m.x}, {m.y} with seq {m.head.seq}"
}

fn report(r: parsed) -> str {
    when r {
        ok(m) -> m.describe()
        bad(why) -> "refused, {why}"
    }
}

let sent = move { head: header { version: 1, flags: 0, kind: 2, seq: 300 }, x: -5, y: 12 }
let wire = move.encode(sent)
print(move.size, bytes.hex_encode(wire))

let received = parse(bytes.hex_decode("1002012cfffb000c"))
print(report(received))
print(received == ok(sent))

for text in [bytes.hex_decode("1009012cfffb000c"), "\x10\x02"] {
    print(parsed.name(parse(text)), report(parse(text)))
}
