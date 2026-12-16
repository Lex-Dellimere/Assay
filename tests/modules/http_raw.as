# answers requests with hand written responses so that the http client can be tried on them
use net
use env

let server = net.listen(num(env.args()[0]))
net.set_timeout(server, 15000)

let pieces = "5\r\nhello\r\n6;a=b\r\n world\r\n0\r\nT: x\r\n\r\n"
let packed = "\x1f\x8b\x08\x00\x00\x00\x00\x00\x02\xff\xcb\x48\xcd\xc9\xc9\x57\x48" +
    "\xaf\xca\x2c\x00\x00\x19\x6a\xd2\xdf\x0a\x00\x00\x00"
let sized = "HTTP/1.1 200 OK\r\nContent-Length: 2\r\n"
let answers = [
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
    "/early": "HTTP/1.1 200 OK\r\nContent-Length: 5\r\n",
    "/continue": "HTTP/1.1 100 Continue\r\n\r\nHTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nok",
    "/unsized": "HTTP/1.1 200 OK\r\nServer: raw\r\n\r\nno length here",
    "/many64": sized + "X: 1\r\n".repeat(63) + "\r\nok",
    "/many65": sized + "X: 1\r\n".repeat(64) + "\r\nok",
    "/redirect": "HTTP/1.1 302 Found\r\nLocation: /plain\r\nContent-Length: 0\r\n\r\n",
    "/gzip": "HTTP/1.1 200 OK\r\nContent-Encoding: gzip\r\nContent-Length: 30\r\n\r\n" + packed
]

for {
    let conn = try net.accept(server) catch e { nil }
    when { conn == nil -> { break } }
    net.set_timeout(conn, 5000)
    let line = try net.read_line(conn) catch e { nil }
    when {
        line == nil -> { net.close(conn); continue }
    }
    let words = line.split(" ")
    let route = words[1].split("?")[0]
    let headers = []
    for {
        let header = net.read_line(conn)
        when { header == nil or len(header) == 0 -> { break } }
        headers.push(header)
    }
    let lengths = headers.filter(fn (h) { h.lower().starts("content-length:") })
    let size = when { len(lengths) > 0 -> num(lengths[0].slice(15).trim()), else -> 0 }
    let body = when { size > 0 -> net.recv(conn, size), else -> "" }
    when {
        route == "/inspect" or route == "/" -> {
            let text = line + "|" + headers.join("|") + "|" + body
            net.send_all(conn, "HTTP/1.1 200 OK\r\nContent-Length: " + str(len(text)) + "\r\n\r\n" +
                    text)
        }
        words[0] == "HEAD" -> {
            net.send_all(conn, "HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\n")
        }
        else -> { net.send_all(conn, answers[route] ?? answers["/missing"]) }
    }
    net.close(conn)
    when { route == "/quit" -> { break } }
}
