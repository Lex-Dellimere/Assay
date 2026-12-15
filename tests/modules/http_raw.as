`answers requests with hand written responses so that the http client can be tried on them`

def net = import "net", os = import "os";

def server = net.listen(num(os.args()[0]));
net.timeout(server, 15);

def pieces = "5\r\nhello\r\n6;a=b\r\n world\r\n0\r\nT: x\r\n\r\n";
def answers = [
    "/plain": "HTTP/1.1 200 OK\r\nContent-Length: 5\r\nX-Tag: one\r\nx-tag: two\r\n\r\nhello",
    "/chunked": "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n" + pieces,
    "/close": "HTTP/1.0 200 OK\r\nServer: raw\r\n\r\nuntil the end",
    "/none": "HTTP/1.1 204 No Content\r\nContent-Length: 7\r\n\r\n",
    "/missing": "HTTP/1.1 404 Not Found\r\nContent-Length: 0\r\n\r\n",
    "/garbage": "garbage\r\n\r\n",
    "/status": "HTTP/1.1 99 Odd\r\nContent-Length: 0\r\n\r\n",
    "/short": "HTTP/1.1 200 OK\r\nContent-Length: 10\r\n\r\nabc",
    "/size": "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\nzz\r\nabc\r\n0\r\n\r\n",
    "/length": "HTTP/1.1 200 OK\r\nContent-Length: ten\r\n\r\n",
    "/early": "HTTP/1.1 200 OK\r\nContent-Length: 5\r\n"
];

loop (nil; true; nil) {
    def conn = try net.accept(server) catch (e) nil;
    cond { ?conn: { break; } }
    net.timeout(conn, 5);
    def line = try net.read_line(conn) catch (e) nil;
    cond {
        ?line: { net.close(conn); continue; }
    }
    def words = line.split(" ");
    def route = words[1].split("?")[0];
    def headers = [];
    loop (nil; true; nil) {
        def header = net.read_line(conn);
        cond { ?header || #header == 0: { break; } }
        headers.push(header);
    }
    def lengths = headers.filter(fun (h) -> h.lower().starts("content-length:"));
    def size = cond { #lengths > 0: num(lengths[0].slice(15).trim()), else: 0 };
    def body = cond { size > 0: net.read(conn, size), else: "" };
    cond {
        route == "/inspect" || route == "/": {
            def text = line + "|" + headers.join("|") + "|" + body;
            net.write(conn, "HTTP/1.1 200 OK\r\nContent-Length: " + str(#text) + "\r\n\r\n" + text);
        },
        words[0] == "HEAD": {
            net.write(conn, "HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\n");
        },
        else: { net.write(conn, answers[route] ?? answers["/missing"]); }
    }
    net.close(conn);
    cond { route == "/quit": { break; } }
}
