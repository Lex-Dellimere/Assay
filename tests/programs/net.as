# the net module on the loopback address

let net = import "net", time = import "time"

let server = net.listen(0)
let port = net.port(server)
assert(port > 0 and port < 65536, "Expected a port")

fn pair() -> array {
    let dialer = net.connect("127.0.0.1", port)
    let answerer = net.accept(server)
    net.timeout(dialer, 2)
    net.timeout(answerer, 2)
    return [dialer, answerer]
}

let [client, peer] = pair()
assert(client != peer and type(client) == "number", "Expected two handles")
assert(net.port(client) != port and net.port(peer) == port, "Expected the ports of two ends")

net.write(client, "hello\r\nworld\nlast")
assert(net.read_line(peer) == "hello", "Expected a line that ends in CRLF")
assert(net.read_line(peer) == "world", "Expected a line that ends in LF")
assert(net.read(peer, 2) == "la", "Expected two bytes")
assert(net.read(peer) == "st", "Expected the rest")
net.write(peer, "pong")
assert(net.read(client, 1000) == "pong", "Expected an answer")
net.write(client, "")
net.write(client, "ab\n\ncd\n")
assert(net.read_line(peer) == "ab" and net.read_line(peer) == "", "Expected an empty line")
assert(net.read_line(peer) == "cd", "Expected the last line")

let text = "0123456789abcdef".repeat(2048)
net.write(client, text)
var got = ""
for len(got) < len(text) { got += net.read(peer, 4096) }
assert(got == text, "Expected 32 KB to arrive in order")

net.write(client, "x\x00y\xff")
assert(net.read(peer) == "x\x00y\xff", "Expected any byte to pass")

net.close(client)
assert(net.read(peer) == "", "Expected an empty string at the end of the stream")
assert(net.read(peer) == "", "Expected the end to stay")
assert(net.read_line(peer) == nil, "Expected nil at the end of the lines")
fn closed() -> any {
    var kind = nil
    for i in 0..200 {
        when { kind == nil -> {
            kind = try net.write(peer, "more") catch e { e.data }
            time.sleep(0.01)
        } }
    }
    return kind
}
assert(closed() == "closed", "Expected a write to a closed peer to fail")
net.close(peer)

let [c2, p2] = pair()
net.timeout(p2, 0.05)
assert(try net.read(p2) catch e { e.data } == "timeout", "Expected a read to time out")
assert(try net.read_line(p2) catch e { e.data } == "timeout", "Expected read_line to time out")
net.write(c2, "late")
assert(net.read(p2) == "late", "Expected the connection to work after a timeout")
net.timeout(p2, 0)
net.close(c2)
net.close(p2)

net.timeout(server, 0.05)
assert(try net.accept(server) catch e { e.data } == "timeout", "Expected accept to time out")
net.timeout(server, 0)

let [c3, p3] = pair()
let [c4, p4] = pair()
net.write(c3, "three")
net.write(c4, "four")
assert(net.read(p4) == "four" and net.read(p3) == "three", "Expected two connections apart")
for h in [c3, p3, c4, p4] { net.close(h) }

let other = net.listen(0, "127.0.0.1")
assert(net.port(other) != port, "Expected a second listener")
assert(try net.listen(port) catch e { e.data } == "io", "Expected a used port to fail")
net.close(other)

let spare = net.listen(0)
let free_port = net.port(spare)
net.close(spare)
assert(
    try net.connect("127.0.0.1", free_port) catch e { e.data } == "refused",
    "Expected refused"
)
assert(
    try net.connect("", 80) catch e { e.data } == "not_found",
    "Expected an empty host to fail"
)
fn refusal(host: str, at: int) -> any { try net.connect(host, at) catch e { e.data } }
assert(refusal("no such host", 80) == "not_found", "Expected a bad name")
assert(refusal("localhost", free_port) == "refused", "Expected localhost to refuse")
let named = net.connect("localhost", port)
net.close(net.accept(server))
net.close(named)
net.close(server)
