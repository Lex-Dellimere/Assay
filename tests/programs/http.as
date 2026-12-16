# the http module: the server with a hand written client, and the client against two servers
use http
use net
use os
use sys
use time
use json

let server = http.listen(0)
let port = net.local_addr(server)["port"]

fn dial() -> int {
    let conn = net.connect("127.0.0.1", port)
    net.set_timeout(conn, 3000)
    return conn
}
fn slurp(conn: int) -> str {
    let text = []
    for {
        let piece = net.recv(conn)
        when { len(piece) == 0 -> { break } }
        text.push(piece)
    }
    return text.join()
}
fn ask(text: str) -> array {
    let conn = dial()
    net.send_all(conn, text)
    let got = http.accept(server)
    return [conn, got]
}

net.set_timeout(server, 3000)
let [c1, r1] = ask(
    "GET /a/b%20c?x=1&y=%20z&w HTTP/1.1\r\nHost: h\r\nX-Num: 1\r\nx-num: 2\r\n\r\n"
)
assert(r1["method"] == "GET" and r1["path"] == "/a/b%20c", "Expected the method and the path")
assert(r1["query"].keys().join(",") == "x,y,w" and r1["query"]["y"] == " z", "Expected the query")
assert(
    r1["headers"]["host"] == "h" and r1["headers"]["x-num"] == "1, 2",
    "Expected lower case headers"
)
assert(
    r1["body"] == "" and r1.keys().join(",") == "method,path,query,headers,body,conn",
    "Expected 6 keys"
)
http.reply(r1, 200, ["Content-Type": "text/plain", "X-A": "b"], "hello")
let answer = slurp(c1)
assert(answer.starts("HTTP/1.1 200 OK\r\n"), "Expected a status line: " + answer)
assert(
    answer.has("\r\ncontent-type: text/plain\r\n") and answer.has("\r\nx-a: b\r\n"),
    "Expected headers"
)
assert(
    answer.has("\r\ncontent-length: 5\r\n") and answer.has("\r\nconnection: close\r\n"),
    "Expected 2"
)
assert(answer.ends("\r\n\r\nhello"), "Expected the body")
net.close(c1)

let [c2, r2] = ask("POST /p HTTP/1.1\r\nHost: h\r\nContent-Length: 11\r\n\r\nhello world")
assert(r2["method"] == "POST" and r2["body"] == "hello world", "Expected a body with a length")
http.reply(r2, 404, nil, "none")
assert(slurp(c2).starts("HTTP/1.1 404 Not Found\r\n"), "Expected 404")
net.close(c2)

let pieces = "5\r\nhello\r\n6;x=y\r\n world\r\n0\r\n\r\n"
let [c3, r3] = ask("POST /c HTTP/1.1\r\nHost: h\r\nTransfer-Encoding: chunked\r\n\r\n" + pieces)
assert(r3["body"] == "hello world", "Expected a chunked body")
http.reply(r3, 200, nil)
let plain = slurp(c3)
assert(plain.has("content-length: 0\r\n") and plain.ends("\r\n\r\n"), "Expected an empty body")
net.close(c3)

let [c4, r4] = ask("HEAD /h HTTP/1.0\r\n\r\n")
http.reply(r4, 200, nil, "body")
let head_only = slurp(c4)
assert(
    head_only.has("content-length: 4\r\n") and head_only.ends("\r\n\r\n"),
    "Expected no body for HEAD"
)
net.close(c4)

let [c5, r5] = ask("GET /n HTTP/1.1\r\nHost: h\r\n\r\n")
http.reply(r5, 204, ["content-length": "5"], "ignored")
let no_body = slurp(c5)
assert(no_body.starts("HTTP/1.1 204 No Content\r\n"), "Expected 204")
assert(not no_body.has("content-length"), "Expected no length for 204")
net.close(c5)

let [c6, r6] = ask("POST /old HTTP/1.0\r\nExpect: 100-continue\r\nContent-Length: 3\r\n\r\nabc")
assert(r6["body"] == "abc", "Expected the body of an HTTP/1.0 request")
http.reply(r6, 200, nil)
let old_answer = slurp(c6)
assert(not old_answer.has("100 Continue"), "Expected no 100 Continue for HTTP/1.0")
net.close(c6)

let junk = dial()
net.send_all(junk, "not a request\r\n\r\n")
let gone = dial()
net.close(gone)
let [c7, r7] = ask("GET /after HTTP/1.1\r\nHost: h\r\n\r\n")
assert(r7["path"] == "/after", "Expected the server to go on after a bad request")
assert(slurp(junk).starts("HTTP/1.1 400 Bad Request\r\n"), "Expected 400 for a bad request")
http.reply(r7, 200, nil, "fine")
net.close(junk)
net.close(c7)
let fits = "GET /many HTTP/1.1\r\nHost: h\r\n" + "X: 1\r\n".repeat(63) + "\r\n"
let [c10, r10] = ask(fits)
assert(
    r10["path"] == "/many" and len(r10["headers"]["x"].split(", ")) == 63,
    "Expected 64 header lines to pass and the repeats to join"
)
http.reply(r10, 200, nil)
net.close(c10)
let chunk_head = "POST /c HTTP/1.1\r\nHost: h\r\nTransfer-Encoding: chunked\r\n\r\n"
let refused = [
    "GET / HTTP/2.0\r\n\r\n",
    "G@T / HTTP/1.1\r\n\r\n",
    "GET x HTTP/1.1\r\n\r\n",
    "GET /many HTTP/1.1\r\nHost: h\r\n" + "X: 1\r\n".repeat(64) + "\r\n",
    "GET /nohost HTTP/1.1\r\n\r\n",
    "POST /both HTTP/1.1\r\nHost: h\r\nContent-Length: 3\r\nTransfer-Encoding: chunked\r\n\r\n",
    chunk_head + "1000001\r\n"
]
for bad in refused {
    let conn = dial()
    net.send_all(conn, bad)
    let good = ask("GET /ok HTTP/1.1\r\nHost: h\r\n\r\n")
    assert(good[1]["path"] == "/ok", "Expected a good request after a bad one")
    assert(slurp(conn).starts("HTTP/1.1 400"), "Expected 400 for " + bad.slice(0, 20))
    http.reply(good[1], 200, nil)
    net.close(conn)
    net.close(good[0])
}
let c8 = dial()
net.send_all(c8, "POST /big HTTP/1.1\r\nHost: h\r\nContent-Length: 99999999\r\n\r\n")
let [c9, r9] = ask("GET /next HTTP/1.1\r\nHost: h\r\n\r\n")
assert(
    r9["path"] == "/next" and slurp(c8).starts("HTTP/1.1 400"),
    "Expected a big body to be refused"
)
http.reply(r9, 200, nil)
net.close(c8)
net.close(c9)
net.close(server)

fn start(script: str) -> str {
    let spare = net.listen(0)
    let at = net.local_addr(spare)["port"]
    net.close(spare)
    let command = "\"$1\" \"$2\" \"$3\" > /dev/null 2>&1 &"
    os.run(["sh", "-c", command, "sh", sys.exe(), script, str(at)])
    var tries = 0
    for tries < 100 {
        let probe = try net.connect("127.0.0.1", at) catch e { nil }
        when { probe != nil -> { net.close(probe); break } }
        time.sleep_ms(50)
        tries += 1
    }
    return "http://127.0.0.1:" + str(at)
}
fn reason(f: fn) -> array { try f() catch e { [e.data, e.message] } }

let raw = start("tests/modules/http_raw.as")
let plain_reply = http.get(raw + "/plain")
assert(plain_reply["status"] == 200 and plain_reply["body"] == "hello", "Expected a plain answer")
assert(
    plain_reply["headers"]["x-tag"] == "one, two",
    "Expected lower case names and joined values"
)
assert(plain_reply.keys().join(",") == "status,headers,body", "Expected three keys")
let chunked = http.get(raw + "/chunked")
assert(chunked["body"] == "hello world" and chunked["status"] == 200, "Expected a chunked body")
assert(http.get(raw + "/close")["body"] == "until the end", "Expected a body up to the close")
assert(
    http.get(raw + "/unsized")["body"] == "no length here",
    "Expected a body with no length to run up to the close"
)
let none = http.get(raw + "/none")
assert(none["status"] == 204 and none["body"] == "", "Expected no body for 204")
assert(http.get(raw + "/missing")["status"] == 404, "Expected a 404 to be an answer")
let head = http.request(["method": "HEAD", "url": raw + "/plain"])
assert(head["status"] == 200 and head["body"] == "", "Expected no body for HEAD")

fn why(f: fn) -> any { try f() catch e { e.data } }
assert(
    reason(fn () { http.get(raw + "/garbage") }) ==
        ["malformed start line", "http.get: malformed start line"],
    "Expected a bad status line to fail"
)
assert(
    why(fn () { http.get(raw + "/status") }) == "bad status code",
    "Expected a bad status to fail"
)
assert(
    why(fn () { http.get(raw + "/short") }) == "connection closed early",
    "Expected a short body to fail"
)
assert(
    why(fn () { http.get(raw + "/size") }) == "bad chunked framing",
    "Expected a bad chunk size to fail"
)
assert(
    why(fn () { http.get(raw + "/length") }) == "bad Content-Length",
    "Expected a bad length to fail"
)
assert(
    why(fn () { http.get(raw + "/early") }) == "connection closed early",
    "Expected an early end to fail"
)

let continued = http.get(raw + "/continue")
assert(
    continued["status"] == 200 and continued["body"] == "ok",
    "Expected the answer after a 100 Continue"
)
let lines64 = http.get(raw + "/many64")
assert(
    lines64["body"] == "ok" and len(lines64["headers"]["x"].split(", ")) == 63,
    "Expected 64 header lines to pass"
)
assert(
    why(fn () { http.get(raw + "/many65") }) == "too many headers",
    "Expected 65 header lines to fail"
)

let capital = raw.slice(0, 4).upper() + raw.slice(4)
assert(capital.starts("HTTP://"), "Expected an upper case scheme")
assert(http.get(capital + "/plain")["body"] == "hello", "Expected HTTP:// to be an address")
let mixed = "Http" + raw.slice(4)
assert(http.get(mixed + "/plain")["body"] == "hello", "Expected Http:// to be an address")
assert(
    http.request(["url": capital + "/plain", "method": "GET"])["status"] == 200,
    "Expected HTTP:// in a request map"
)

let inspect = http.get(raw + "/inspect?a=1&b=x%20y", ["X-Extra": "yes"])["body"]
let seen = inspect.split("|").map(fn (h) { h.lower() })
assert(seen[0] == "get /inspect?a=1&b=x%20y http/1.1", "Expected the request line: " + seen[0])
assert(
    seen.has("host: " + raw.slice(7)) and seen.has("connection: close"),
    "Expected Host and Connection"
)
assert(seen.has("x-extra: yes"), "Expected the given header")
assert(not seen.any(fn (h) { h.starts("content-length") }), "Expected no length for a GET")
let posted = http.post(raw + "/inspect", "a=1", ["Content-Type": "text/x"])["body"].split("|")
assert(
    posted[0] == "POST /inspect HTTP/1.1" and posted[len(posted) - 1] == "a=1",
    "Expected a post"
)
let posted_lower = posted.map(fn (h) { h.lower() })
assert(
    posted_lower.has("content-length: 3") and posted_lower.has("content-type: text/x"),
    "Expected post headers"
)
let empty_post = http.post(raw + "/inspect", "")["body"].split("|").map(fn (h) { h.lower() })
assert(empty_post.has("content-length: 0"), "Expected a length of 0 for a post with no body")
let no_length = http.request(["method": "POST", "url": raw + "/inspect"])["body"]
assert(no_length.lower().has("|content-length: 0|"), "Expected a length of 0 for no body")
let bodiless = http.request(["url": raw + "/inspect", "method": "DELETE"])["body"]
assert(not bodiless.lower().has("content-length"), "Expected no length for a DELETE")
assert(
    why(fn () { http.get(raw + "/inspect", ["Content-Length": "5"]) }) ==
        "Content-Length, Transfer-Encoding and Connection are set by the client",
    "Expected a given length on a GET to fail"
)
assert(
    why(fn () { http.post(raw + "/inspect", "abc", ["content-length": "99"]) }) ==
        "Content-Length, Transfer-Encoding and Connection are set by the client",
    "Expected a given length on a post to fail"
)
let put = http.request(["method": "PUT", "url": raw + "/inspect", "body": "xyz", "headers": [:]])
assert(put["body"].starts("PUT /inspect HTTP/1.1|"), "Expected a PUT")
assert(
    http.get(raw + "/inspect#frag")["body"].starts("GET /inspect HTTP/1.1|"),
    "Expected no fragment"
)
assert(http.get(raw)["body"].starts("GET / HTTP/1.1|"), "Expected the path / for no path")

let packed = http.get(raw + "/gzip")
assert(packed["body"] == "hello gzip", "Expected a gzip body to be decoded")
assert(not packed["headers"].has("content-encoding"), "Expected the coding to be left out")
let found = http.get(raw + "/redirect")
assert(found["status"] == 302 and found["headers"]["location"] == "/plain", "Expected a 302")
let followed = http.request(["url": raw + "/redirect", "redirects": 1])
assert(followed["status"] == 200 and followed["body"] == "hello", "Expected the redirect to run")
http.get(raw + "/quit")

let app = start("tests/modules/http_app.as")
let hi = http.get(app + "/hi")
assert(hi["status"] == 200 and hi["body"] == "hi", "Expected hi")
assert(hi["headers"]["content-type"] == "text/plain", "Expected the header of the server")
assert(
    hi["headers"]["content-length"] == "2" and hi["headers"]["connection"] == "close",
    "Expected 2"
)
let echoed = http.post(app + "/echo", "a body\r\nwith lines", ["Content-Type": "text/x"])
assert(echoed["status"] == 201 and echoed["body"] == "a body\r\nwith lines", "Expected an echo")
assert(
    echoed["headers"]["x-type"] == "text/x" and echoed["headers"]["x-method"] == "POST",
    "Expected 2"
)
let big = "0123456789".repeat(20000)
assert(http.post(app + "/echo", big)["body"] == big, "Expected a body of 200 KB")
let query = json.parse(http.get(app + "/query?name=a%20b&n=2&flag")["body"])
assert(query["name"] == "a b" and query["n"] == "2" and query["flag"] == "", "Expected the query")
let sent = json.parse(http.get(app + "/headers", ["Accept": "text/plain"])["body"])
assert(sent["accept"] == "text/plain" and sent["connection"] == "close", "Expected the headers")
assert(http.get(app + "/empty")["status"] == 204, "Expected 204 from the server")
assert(http.get(app + "/other")["body"] == "no /other", "Expected 404 with a body")
assert(
    http.request(["url": app + "/hi"])["body"] == "hi",
    "Expected the method GET to be the default"
)
let tail = http.request(["method": "HEAD", "url": app + "/hi"])
assert(tail["status"] == 200 and tail["body"] == "", "Expected a HEAD to the server")
let expecting = net.connect("127.0.0.1", num(app.slice(app.find(":", 7) + 1)))
net.set_timeout(expecting, 3000)
let expect_head = "POST /echo HTTP/1.1\r\nHost: h\r\nExpect: 100-continue\r\n" +
    "Content-Length: 3\r\n\r\n"
net.send_all(expecting, expect_head)
assert(net.read_line(expecting) == "HTTP/1.1 100 Continue", "Expected 100 Continue")
assert(net.read_line(expecting) == "", "Expected the end of the 100 head")
net.send_all(expecting, "abc")
let final = slurp(expecting)
assert(
    final.starts("HTTP/1.1 201 Created\r\n") and final.ends("\r\n\r\nabc"),
    "Expected the answer"
)
net.close(expecting)
assert(http.get(app + "/quit")["body"] == "bye", "Expected the server to say bye")

fn kind(f: fn) -> any { try f() catch e { e.data } }
let idle = net.listen(0)
let closed_port = net.local_addr(idle)["port"]
net.close(idle)
let closed = "127.0.0.1:" + str(closed_port) + "/"
assert(
    kind(fn () { http.get("http://" + closed) }) == "connect failed: connection refused",
    "Expected refused"
)
assert(
    kind(fn () { http.get("HTTP://" + closed) }) == "connect failed: connection refused",
    "Expected a try to connect for HTTP://"
)
assert(
    kind(fn () { http.get("https://" + closed) }) == "connect failed: connection refused",
    "Expected a try to connect for https://"
)
assert(kind(fn () { http.get("ftp://host/") }) == "bad URL", "Expected another scheme to fail")
assert(kind(fn () { http.get("/path") }) == "bad URL", "Expected an address with no host to fail")
assert(kind(fn () { http.get("http://") }) == "bad URL", "Expected an empty host to fail")
assert(kind(fn () { http.get("http://a b/") }) == "bad URL", "Expected a bad address to fail")
