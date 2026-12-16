# the net module on the loopback address
use net
use time

let server = net.listen(0)
let port = net.local_addr(server)["port"]
assert(port > 0 and port < 65536, "Expected a port")

fn pair() -> array {
    let dialer = net.connect("127.0.0.1", port)
    let answerer = net.accept(server)
    net.set_timeout(dialer, 2000)
    net.set_timeout(answerer, 2000)
    return [dialer, answerer]
}

let [client, peer] = pair()
assert(client != peer and type(client) == "number", "Expected two handles")
assert(net.local_addr(client)["port"] != port, "Expected a port for the dialer")
assert(net.local_addr(peer)["port"] == port, "Expected the answerer on the port of the listener")
assert(net.peer_addr(peer)["port"] == net.local_addr(client)["port"], "Expected the peer port")
assert(net.local_addr(server)["host"] == "127.0.0.1", "Expected the loopback address")
assert(net.local_addr(server)["family"] == 4, "Expected an IPv4 address")

net.send_all(client, "hello\r\nworld\nlast")
assert(net.read_line(peer) == "hello", "Expected a line that ends in CRLF")
assert(net.read_line(peer) == "world", "Expected a line that ends in LF")
assert(net.recv(peer, 2) == "la", "Expected two bytes")
assert(net.recv(peer) == "st", "Expected the rest")
net.send_all(peer, "pong")
assert(net.recv(client, 1000) == "pong", "Expected an answer")
net.send_all(client, "")
net.send_all(client, "ab\n\ncd\n")
assert(net.read_line(peer) == "ab" and net.read_line(peer) == "", "Expected an empty line")
assert(net.read_line(peer) == "cd", "Expected the last line")

let text = "0123456789abcdef".repeat(2048)
net.send_all(client, text)
var got = ""
for len(got) < len(text) { got += net.recv(peer, 4096) }
assert(got == text, "Expected 32 KB to arrive in order")

net.send_all(client, "x\x00y\xff")
assert(net.recv(peer) == "x\x00y\xff", "Expected any byte to pass")

net.close(client)
assert(net.recv(peer) == "", "Expected an empty string at the end of the stream")
assert(net.recv(peer) == "", "Expected the end to stay")
assert(net.read_line(peer) == nil, "Expected nil at the end of the lines")
fn closed() -> any {
    var kind = nil
    for i in 0..200 {
        when { kind == nil -> {
            kind = try net.send_all(peer, "more") catch e { e.data }
            time.sleep_ms(10)
        } }
    }
    return kind
}
assert(closed() == "closed", "Expected a write to a closed peer to fail")
net.close(peer)

let [c2, p2] = pair()
net.set_timeout(p2, 50)
assert(try net.recv(p2) catch e { e.data } == "timeout", "Expected a read to time out")
assert(try net.read_line(p2) catch e { e.data } == "timeout", "Expected read_line to time out")
net.send_all(c2, "late")
assert(net.recv(p2) == "late", "Expected the connection to work after a timeout")
net.set_timeout(p2, 0)
net.close(c2)
net.close(p2)

net.set_timeout(server, 50)
assert(try net.accept(server) catch e { e.data } == "timeout", "Expected accept to time out")
net.set_timeout(server, 0)

let [c3, p3] = pair()
let [c4, p4] = pair()
net.send_all(c3, "three")
net.send_all(c4, "four")
assert(net.recv(p4) == "four" and net.recv(p3) == "three", "Expected two connections apart")
for h in [c3, p3, c4, p4] { net.close(h) }

let other = net.listen(0, "127.0.0.1")
assert(net.local_addr(other)["port"] != port, "Expected a second listener")
assert(try net.listen(port) catch e { e.data } == "io", "Expected a used port to fail")
net.close(other)

let spare = net.listen(0)
let free_port = net.local_addr(spare)["port"]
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

let [c5, p5] = pair()
net.set_option(c5, "nodelay", true)
net.set_option(c5, "keepalive", false)
assert(net.wait(p5, "read", 0) == false, "Expected nothing to read yet")
assert(net.wait(c5, "write", 0), "Expected room to write")
net.send_all(c5, "ab\ncd")
assert(net.wait(p5, "read", 2000), "Expected data to read")
assert(net.read_line(p5) == "ab", "Expected a line")
assert(net.wait(p5, "read", 0), "Expected the rest to wait in the buffer")
assert(net.recv(p5) == "cd", "Expected the rest of the buffer")
net.shutdown(c5, 1)
assert(net.recv(p5) == "", "Expected the end of the stream after a shutdown")
net.send_all(p5, "still open")
assert(net.recv(c5) == "still open", "Expected the other direction to stay open")
net.close(c5)
net.close(p5)

let [c6, p6] = pair()
net.set_timeout(c6, 100)
net.close(p6)
assert(net.recv(c6) == "", "Expected the end of the stream")
net.close(c6)

assert(net.resolve("127.0.0.1") == ["127.0.0.1"], "Expected a literal address to resolve to itself")
assert(net.resolve("::1", 6) == ["::1"], "Expected an IPv6 literal")
assert(net.resolve("localhost", 4) == ["127.0.0.1"], "Expected the IPv4 loopback")
assert(
    try net.resolve("127.0.0.1", 6) catch e { e.data } == "not_found",
    "Expected the other family to fail"
)
assert(net.addr_parse("2001:db8:0:0::1")["host"] == "2001:db8::1", "Expected the short form")
assert(net.addr_parse("10.1.2.3")["family"] == 4, "Expected a family")
assert(try net.addr_parse("10.1.2") catch e { e.data } == "syntax", "Expected a bad address")
assert(net.split_host_port("example.com:8080")["port"] == 8080, "Expected a port")
assert(net.split_host_port("[::1]:80")["host"] == "::1", "Expected a host without brackets")
assert(net.split_host_port("example.com", 443)["port"] == 443, "Expected the default port")
assert(try net.split_host_port("a:b") catch e { e.data } == "syntax", "Expected a bad port")
assert(net.addr_format("2001:db8::1", 443) == "[2001:db8::1]:443", "Expected brackets")
assert(net.addr_format("192.0.2.1", 80) == "192.0.2.1:80", "Expected a plain pair")

let v6 = try net.listen(0, "::1") catch e { nil }
when { v6 != nil -> {
    let there = net.connect("::1", net.local_addr(v6)["port"])
    let here = net.accept(v6)
    assert(net.local_addr(here)["family"] == 6, "Expected an IPv6 connection")
    net.send_all(there, "six")
    assert(net.recv(here) == "six", "Expected data over IPv6")
    for h in [there, here, v6] { net.close(h) }
} }
net.close(server)
