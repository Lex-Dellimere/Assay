# a framed protocol: a sync byte, a header, a body of the length it says and a crc

let bytes = import "bytes"

type sync = mark: 165 as u8
type kind = ping: 1 | data: 2 | quit: 3 as u8
type head = { kind: kind, length: u16 }
type frame = {
    sync: sync,
    head: head,
    body: bytes(head.length),
    crc: u16
} big where it.crc == crc(it.body)

fn crc(text: str) -> int {
    var sum = 0xffff
    for byte in text {
        sum = sum ^ (byte << 8)
        for bit in 0..8 {
            let shifted = (sum << 1) & 0xffff
            sum = when { sum & 0x8000 != 0 -> shifted ^ 0x1021, else -> shifted }
        }
    }
    return sum
}

fn make(which: kind, body: str) -> frame {
    let header = head { kind: which, length: len(body) }
    frame { sync: mark, head: header, body: body, crc: crc(body) }
}

fn name_of(k: kind) -> str {
    when { k == ping -> "ping", k == data -> "data", else -> "quit" }
}

let stream = frame.encode(make(ping, ""))
    + frame.encode(make(data, "hello"))
    + frame.encode(make(quit, "bye"))
print(len(stream), "bytes,", frame.min_size, "of them fixed")
print(bytes.hex(stream))

var at = 0
for at < len(stream) {
    let [received, next] = frame.decode_at(stream, at)
    print(at, name_of(received.head.kind), "[{received.body}]", received.crc)
    at = next
}

let wire = frame.encode(make(data, "hello"))
let damaged = wire.slice(0, 6) + "J" + wire.slice(7)
print(try frame.decode(damaged) catch e { e.data })
print(try frame.decode(wire.slice(0, 7)) catch e { e.data })
