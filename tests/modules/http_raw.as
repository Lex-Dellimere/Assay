# answers requests with hand written responses so that the http client can be tried on them

let net = import "net", os = import "os"

let server = net.listen(num(os.args()[0]))
net.timeout(server, 15)

let pieces = "5\r\nhello\r\n6;a=b\r\n world\r\n0\r\nT: x\r\n\r\n"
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
    "/early": "HTTP/1.1 200 OK\r\nContent-Length: 5\r\n"
]

for {
    let conn = try net.accept(server) catch e { nil }
    when { conn == nil -> { break } }
    net.timeout(conn, 5)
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
    let body = when { size > 0 -> net.read(conn, size), else -> "" }
    when {
        route == "/inspect" or route == "/" -> {
            let text = line + "|" + headers.join("|") + "|" + body
            net.write(conn, "HTTP/1.1 200 OK\r\nContent-Length: " + str(len(text)) + "\r\n\r\n" +
                    text)
        }
        words[0] == "HEAD" -> {
            net.write(conn, "HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\n")
        }
        else -> { net.write(conn, answers[route] ?? answers["/missing"]) }
    }
    net.close(conn)
    when { route == "/quit" -> { break } }
}
