# makes and answers http/1.1 requests over net

use net
use url

let body_limit = 268435456
let reasons = [
    200: "OK",
    201: "Created",
    202: "Accepted",
    204: "No Content",
    301: "Moved Permanently",
    302: "Found",
    304: "Not Modified",
    400: "Bad Request",
    401: "Unauthorized",
    403: "Forbidden",
    404: "Not Found",
    405: "Method Not Allowed",
    409: "Conflict",
    413: "Payload Too Large",
    500: "Internal Server Error",
    501: "Not Implemented",
    503: "Service Unavailable"
]
let marks = "!#$%&'*+-.^_`|~".bytes()
let pending = [:]
let refusal = "HTTP/1.1 400 Bad Request\r\ncontent-length: 0\r\nconnection: close\r\n\r\n"

fn refuse(who: str, why: str) -> nil { error(who + ": " + why, "syntax") }

fn is_token(word: str) -> bool {
    for b in word {
        let plain = b >= '0' and b <= '9' or b >= 'a' and b <= 'z' or b >= 'A' and b <= 'Z'
        when { not plain and not marks.has(b) -> { return false } }
    }
    return len(word) > 0
}

fn is_clean(word: str) -> bool {
    for b in word {
        when { b == '\r' or b == '\n' or b == 0 -> { return false } }
    }
    return true
}

type is_headers = map? where headers_hold(it)

fn headers_hold(headers: map?) -> bool {
    when { headers == nil -> { return true } }
    for k, v in headers {
        when { type(k) != "string" or type(v) != "string" -> { return false } }
        when { not is_token(k) or not is_clean(v) -> { return false } }
    }
    return true
}

fn whole(digits: str) -> int? {
    for b in digits {
        when { b < '0' or b > '9' -> { return nil } }
    }
    return when { len(digits) == 0 or len(digits) > 12 -> nil, else -> num(digits) }
}

fn read_head(conn: int, who: str) -> array? {
    let first = net.read_line(conn)
    when { first == nil -> { return nil } }
    let headers = [:]
    for {
        let line = net.read_line(conn) ?? error(who + ": the head ends early", "closed")
        when { len(line) == 0 -> { break } }
        when { len(headers) >= 100 -> { refuse(who, "more than 100 headers") } }
        let colon = line.find(":")
        when { colon == nil or colon == 0 -> { refuse(who, "a header line has no name") } }
        let name = line.slice(0, colon)
        when { not is_token(name) -> { refuse(who, "a bad header name") } }
        let value = line.slice(colon + 1).trim()
        let key = name.lower()
        headers[key] = when { headers.has(key) -> headers[key] + ", " + value, else -> value }
    }
    return [first, headers]
}

fn read_exact(conn: int, count: int, who: str) -> str {
    let parts = []
    var left = count
    for left > 0 {
        let piece = net.recv(conn, when { left > 65536 -> 65536, else -> left })
        when { len(piece) == 0 -> { error(who + ": the body ends early", "closed") } }
        parts.push(piece)
        left -= len(piece)
    }
    return parts.join()
}

fn read_rest(conn: int, who: str) -> str {
    let parts = []
    var total = 0
    for {
        let piece = net.recv(conn)
        when { len(piece) == 0 -> { break } }
        total += len(piece)
        when { total > body_limit -> { error(who + ": the body is too large", "io") } }
        parts.push(piece)
    }
    return parts.join()
}

fn read_chunks(conn: int, who: str, limit: int) -> str {
    let parts = []
    var total = 0
    for {
        let line = net.read_line(conn) ?? error(who + ": the body ends early", "closed")
        let digits = line.split(";")[0].trim()
        let size = when { len(digits) == 0 or len(digits) > 8 -> nil, else -> num("0x" + digits) }
        when { size == nil or size != (size | 0) or size < 0 -> {
            refuse(who, "a bad chunk size")
        } }
        when { size == 0 -> { break } }
        total += size
        when { total > limit -> { refuse(who, "the body is too large") } }
        parts.push(read_exact(conn, size, who))
        when { net.read_line(conn) != "" -> {
            refuse(who, "a chunk has no line break at its end")
        } }
    }
    for {
        let line = net.read_line(conn) ?? error(who + ": the body ends early", "closed")
        when { len(line) == 0 -> { break } }
    }
    return parts.join()
}

fn read_body(conn: int, headers: map, who: str, limit: int) -> str {
    let coding = (headers["transfer-encoding"] ?? "").lower()
    let length = headers["content-length"]
    when {
        coding != "" and length != nil -> { refuse(who, "both a transfer encoding and a length") }
        coding == "chunked" -> { return read_chunks(conn, who, limit) }
        coding != "" -> { refuse(who, "an unknown transfer encoding") }
        length == nil -> { return "" }
    }
    let count = whole(length)
    when { count == nil -> { refuse(who, "a bad Content-Length") } }
    when { count > limit -> { refuse(who, "the body is too large") } }
    return read_exact(conn, count, who)
}

fn read_response(conn: int, method: str, who: str) -> map {
    let head = read_head(conn, who) ?? error(who + ": the server closed the connection", "closed")
    let [line, headers] = head
    let words = line.split(" ")
    when { len(words) < 2 or not words[0].starts("HTTP/1.") -> {
        refuse(who, "a bad status line")
    } }
    let status = whole(words[1])
    when { status == nil or status < 100 or status > 599 -> { refuse(who, "a bad status code") } }
    let empty = method == "HEAD" or status < 200 or status == 204 or status == 304
    let body = when {
        empty -> ""
        headers.has("transfer-encoding") or headers.has("content-length") -> {
            read_body(conn, headers, who, body_limit)
        }
        else -> read_rest(conn, who)
    }
    return ["status": status, "headers": headers, "body": body]
}

fn split_address(address: str, who: str) -> array {
    when {
        address.lower().starts("https:") -> { error(who + ": https is not supported", "no_tls") }
    }
    let parts = url.parse(address)
    when { parts["scheme"] != "http" -> { refuse(who, "the address is not an http address") } }
    let host = parts["host"]
    when { host == nil or len(host) == 0 -> { refuse(who, "the address has no host") } }
    let path = when { len(parts["path"]) == 0 -> "/", else -> parts["path"] }
    let target = url.text(["path": path, "query": parts["query"]])
    return [host, parts["port"] ?? 80, target]
}

pub fn request(options: map) -> map {
    let who = "http.request"
    let address = options["url"]
    let method = options["method"] ?? "GET"
    let given = options["headers"]
    let body = options["body"]
    assert(type(address) == "string", "http.request: \"url\" must be a string")
    assert(type(method) == "string" and is_token(method), "http.request: bad \"method\"")
    assert(headers_hold(given), "http.request: \"headers\" must be a map of strings")
    assert(body == nil or type(body) == "string", "http.request: \"body\" must be a string")
    let [host, port, target] = split_address(address, who)
    let out = ["host": when { port == 80 -> host, else -> host + ":" + str(port) }]
    for k, v in given ?? [:] { out[k.lower()] = v }
    out.remove("transfer-encoding")
    out["connection"] = "close"
    let sends = body != nil or method == "POST" or method == "PUT"
    when { sends -> { out["content-length"] = str(len(body ?? "")) } }
    let lines = [method + " " + target + " HTTP/1.1"]
    for k, v in out { lines.push(k + ": " + v) }
    let conn = net.connect(host, port)
    net.set_timeout(conn, 30000)
    let result = try {
        net.send_all(conn, lines.join("\r\n") + "\r\n\r\n" + (body ?? ""))
        read_response(conn, method, who)
    } catch e { e }
    net.close(conn)
    when { type(result) == "record" -> { error(result) } }
    return result
}

pub fn listen(port: int, host: str = "127.0.0.1") -> int { net.listen(port, host) }

fn read_request(conn: int) -> map {
    let who = "http.accept"
    let head = read_head(conn, who) ?? error(who + ": the connection closed first", "closed")
    let [line, headers] = head
    let words = line.split(" ")
    let shaped = len(words) == 3 and is_token(words[0]) and words[1].starts("/")
    when { not shaped -> { refuse(who, "a bad request line") } }
    when { words[2] != "HTTP/1.1" and words[2] != "HTTP/1.0" -> { refuse(who, "a bad version") } }
    let target = url.parse(words[1])
    when {
        (headers["expect"] ?? "").lower() == "100-continue" -> {
            net.send_all(conn, "HTTP/1.1 100 Continue\r\n\r\n")
        }
    }
    let body = read_body(conn, headers, who, 16777216)
    return [
        "method": words[0],
        "path": target["path"],
        "query": target["query"],
        "headers": headers,
        "body": body
    ]
}

pub fn accept(server: int) -> map {
    for {
        let conn = net.accept(server)
        net.set_timeout(conn, 10000)
        let got = try read_request(conn) catch e { e }
        when {
            type(got) == "map" -> { pending[got] = conn; return got }
            got.data == "syntax" -> {
                try net.send_all(conn, refusal) catch e { nil }
            }
        }
        net.close(conn)
    }
}

type is_pending = map where pending.has(it)

type status_code = int where it >= 100 and it <= 599

pub fn reply(asked: is_pending, status: status_code, headers: is_headers, body: str = "") -> nil {
    let conn = pending[asked]
    pending.remove(asked)
    let out = [:]
    for k, v in headers ?? [:] { out[k.lower()] = v }
    let bodiless = status < 200 or status == 204 or status == 304
    out.remove("transfer-encoding")
    out["connection"] = "close"
    when {
        bodiless -> { out.remove("content-length") }
        else -> { out["content-length"] = str(len(body)) }
    }
    let lines = ["HTTP/1.1 " + str(status) + " " + (reasons[status] ?? "Status")]
    for k, v in out { lines.push(k + ": " + v) }
    let head = lines.join("\r\n") + "\r\n\r\n"
    let sent = when { bodiless or asked["method"] == "HEAD" -> head, else -> head + body }
    net.set_timeout(conn, 10000)
    try net.send_all(conn, sent) catch e { nil }
    net.close(conn)
}

pub fn get(address: str, headers: is_headers? = nil) -> map {
    request(["method": "GET", "url": address, "headers": headers])
}

pub fn post(address: str, body: str, headers: is_headers? = nil) -> map {
    request(["method": "POST", "url": address, "body": body, "headers": headers])
}
