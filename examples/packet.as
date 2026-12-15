# a game packet is a record whose layout, encode and decode follow from its description

let bytes = import "bytes"

type msg_kind = u8 where it < 4

type header = { version: u4, flags: u4, kind: msg_kind, seq: u16 } big

type move = { head: header, x: i16, y: i16 } big

fn describe(m: move) -> str {
    "move to {m.x}, {m.y} with seq {m.head.seq}"
}

let sent = move { head: header { version: 1, flags: 0, kind: 2, seq: 300 }, x: -5, y: 12 }
let wire = move.encode(sent)
print(move.size, bytes.hex(wire))

let received = move.decode(bytes.unhex("1002012cfffb000c"))
print(received.describe())
print(received == sent)

let corrupt = try move.decode(bytes.unhex("1009012cfffb000c")) catch e { e.data }
let short = try move.decode("\x10\x02") catch e { e.data }
print(corrupt, short)
