# a connection reads frames off the wire and moves through its states, and every state answers
# every kind of frame

type kind = hello: 1 | data: 2 | bye: 3 as u8
type frame = { kind: kind, length: u16, body: bytes(length) } big
type state = waiting | open | closed

fn next(s: state, k: kind) -> state {
    when s, k {
        waiting, hello -> open
        waiting, any -> closed
        open, data -> open
        open, any -> closed
        closed, any -> closed
    }
}

fn name(k: kind) -> str {
    when k {
        hello -> "hello"
        data -> "data"
        bye -> "bye"
    }
}

fn frame_of(k: kind, body: str) -> frame { frame { kind: k, length: len(body), body: body } }

let sent = [
    frame_of(hello, ""),
    frame_of(data, "move 3"),
    frame_of(data, "jump"),
    frame_of(bye, "")
]
let wire = sent.map(fn (f) { frame.encode(f) }).join()

var at = 0
var now = waiting
for at < len(wire) {
    let [got, after] = frame.decode_at(wire, at)
    now = next(now, got.kind)
    print("{name(got.kind)} with {got.length} bytes, now {now}")
    at = after
}
