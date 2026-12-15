`the net module on the loopback address`

def net = import "net", time = import "time";

def server = net.listen(0);
def port = net.port(server);
assert(port > 0 && port < 65536, "Expected a port");

def pair = fun () -> {
    def dialer = net.connect("127.0.0.1", port);
    def answerer = net.accept(server);
    net.timeout(dialer, 2);
    net.timeout(answerer, 2);
    ret [dialer, answerer];
};

def [client, peer] = pair();
assert(client != peer && type(client) == "number", "Expected two handles");
assert(net.port(client) != port && net.port(peer) == port, "Expected the ports of two ends");

net.write(client, "hello\r\nworld\nlast");
assert(net.read_line(peer) == "hello", "Expected a line that ends in CRLF");
assert(net.read_line(peer) == "world", "Expected a line that ends in LF");
assert(net.read(peer, 2) == "la", "Expected two bytes");
assert(net.read(peer) == "st", "Expected the rest");
net.write(peer, "pong");
assert(net.read(client, 1000) == "pong", "Expected an answer");
net.write(client, "");
net.write(client, "ab\n\ncd\n");
assert(net.read_line(peer) == "ab" && net.read_line(peer) == "", "Expected an empty line");
assert(net.read_line(peer) == "cd", "Expected the last line");

def text = "0123456789abcdef".repeat(2048);
net.write(client, text);
var got = "";
loop (nil; #got < #text; nil) { got += net.read(peer, 4096); }
assert(got == text, "Expected 32 KB to arrive in order");

net.write(client, "x\x00y\xff");
assert(net.read(peer) == "x\x00y\xff", "Expected any byte to pass");

net.close(client);
assert(net.read(peer) == "", "Expected an empty string at the end of the stream");
assert(net.read(peer) == "", "Expected the end to stay");
assert(?net.read_line(peer), "Expected nil at the end of the lines");
def closed = fun () -> {
    var kind = nil;
    for (i in 0..200) {
        cond { ?kind: { kind = try net.write(peer, "more") catch (e) e.data; time.sleep(0.01); } }
    }
    ret kind;
};
assert(closed() == "closed", "Expected a write to a closed peer to fail");
net.close(peer);

def [c2, p2] = pair();
net.timeout(p2, 0.05);
assert((try net.read(p2) catch (e) e.data) == "timeout", "Expected a read to time out");
assert((try net.read_line(p2) catch (e) e.data) == "timeout", "Expected read_line to time out");
net.write(c2, "late");
assert(net.read(p2) == "late", "Expected the connection to work after a timeout");
net.timeout(p2, 0);
net.close(c2);
net.close(p2);

net.timeout(server, 0.05);
assert((try net.accept(server) catch (e) e.data) == "timeout", "Expected accept to time out");
net.timeout(server, 0);

def [c3, p3] = pair();
def [c4, p4] = pair();
net.write(c3, "three");
net.write(c4, "four");
assert(net.read(p4) == "four" && net.read(p3) == "three", "Expected two connections apart");
for (h in [c3, p3, c4, p4]) { net.close(h); }

def other = net.listen(0, "127.0.0.1");
assert(net.port(other) != port, "Expected a second listener");
assert((try net.listen(port) catch (e) e.data) == "io", "Expected a used port to fail");
net.close(other);

def spare = net.listen(0);
def free_port = net.port(spare);
net.close(spare);
assert((try net.connect("127.0.0.1", free_port) catch (e) e.data) == "refused", "Expected refused");
assert((try net.connect("", 80) catch (e) e.data) == "not_found", "Expected an empty host to fail");
def refusal = fun (host, at) -> try net.connect(host, at) catch (e) e.data;
assert(refusal("no such host", 80) == "not_found", "Expected a bad name");
assert(refusal("localhost", free_port) == "refused", "Expected localhost to refuse");
def named = net.connect("localhost", port);
net.close(net.accept(server));
net.close(named);
net.close(server);
