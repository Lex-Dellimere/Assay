# a status register is one byte of bit fields, read from a device and written back

let bytes = import "bytes"

type status = { ready: u1, error: u1, mode: u2, count: u4 }

fn describe(s: status) -> str {
    let state = when { s.error == 1 -> "error", s.ready == 1 -> "ready", else -> "busy" }
    return "{state}, mode {s.mode}, {s.count} queued"
}

for raw in ["\x83", "\x40", "\x2f"] {
    print(bytes.hex(raw), status.decode(raw).describe())
}

let written = status.encode(status { ready: 1, error: 0, mode: 2, count: 5 })
print(status.size, bytes.hex(written))
