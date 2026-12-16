# http

`use http`

HTTP/1.1 over [net](net.md). The server side binds
[std http](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/http.mettle), which
reads requests and writes replies. The client binds the registry package
[fetch](https://github.com/Lex-Dellimere/Fetch), which sends the request and reads the answer.
Each exchange uses one connection, which closes when the answer ends.

## Client

An address is `http://host:port/path?query` or the same with `https`. The scheme may be in any
case. The port is 80 for `http` and 443 for `https` when left out, and the path is `/`.

- `http.get(address, headers)` sends a GET request.
- `http.post(address, body, headers)` sends a POST request with `body`.
- `http.request(options)` sends the request that the map `options` describes. `"url"` is the
  address and is required. `"method"` is `"GET"` when left out. `"headers"` is a map of names to
  string values, and `"body"` is a string. `"redirects"` is the number of redirects to follow,
  from 0 to 20, and is 0 when left out.

`headers` may be left out. Each function returns a map with `"status"`, the status code as a
number, `"headers"`, a map with lower case names, and `"body"`, a string. A header that occurs
more than once becomes one value, with the parts joined by `", "`. An answer to a `HEAD`
request, and one with status 1xx, 204 or 304, has the body `""`.

The request carries `Host`, `Accept-Encoding` and `Connection: close`. A body, or the method
`POST`, `PUT` or `PATCH`, adds `Content-Length`, which is 0 for a request with no body. A
request with no body and another method sends no `Content-Length`. `Content-Length`,
`Transfer-Encoding` and `Connection` belong to the client, and a request that passes one in
`headers` fails. A header in `headers` replaces a header of the same name that the client
would send.

An answer may have a `Content-Length`, be chunked, or have neither and end with the
connection. A `100 Continue` and other answers with status 1xx before the final one are
skipped. An answer with `Content-Encoding` of `gzip` or `deflate` is decoded, and its
`Content-Encoding` and `Content-Length` headers are left out. A body above 64 megabytes, and an
answer with more than 64 header lines, fail.

A status other than 2xx is an answer. A redirect is an answer too unless `"redirects"` allows
it: with `"redirects": 1` the client follows one redirect and returns the answer to the next
request. A request waits at most 30 seconds in all.

## Server

- `http.listen(port, host)` starts a server and returns it. `host` is `"127.0.0.1"` when left
  out. The server is a listener of [net](net.md), so `net.local_addr` and `net.close` take it.
- `http.accept(server)` waits for a request and returns a map with `"method"`, `"path"`,
  `"query"`, `"headers"`, `"body"` and `"conn"`. `"path"` keeps its escapes. `"query"` is the
  decoded map of [url](url.md). `"headers"` has lower case names, and a header that occurs more
  than once is one value with the parts joined by `", "`. `"conn"` is the connection of
  [net](net.md) that carries the request, which `net.peer_addr` takes.
- `http.reply(request, status, headers, body)` answers a request that `http.accept` returned,
  and closes its connection. `headers` may be `nil` and `body` may be left out. The reply adds
  `Content-Length` and `Connection: close`, and the status line gets the standard text of the
  status. A reply to a `HEAD` request sends the length and no body. A reply with status 1xx, 204
  or 304 sends no length and no body.

A request that breaks the rules gets the answer 400 and `http.accept` waits for the next one.
The rules are those of std http, which reads requests strictly:

- The head, up to the blank line, holds at most 65536 bytes and 64 header lines. A repeated
  header counts once for each line.
- The target starts with `/`, the version is `HTTP/1.0` or `HTTP/1.1`, and an `HTTP/1.1`
  request has exactly one `Host`.
- A line break is `\r\n`, and a header line does not start with a space or a tab.
- `Content-Length` is plain digits, and a request has not both `Content-Length` and
  `Transfer-Encoding`. A chunked body ends with the empty chunk.
- A body, with a length or in chunks, holds at most 16 megabytes.
- The `query` holds no `%` that two hex digits do not follow.

A request with `Expect: 100-continue` and a body gets the answer 100 before its body is read,
when its version is `HTTP/1.1`. A server waits at most 10 seconds for the head of a request, and
at most 10 seconds for each further read of a body.

`http.reply` raises a fault for a request that was answered already, and for a status below 100
or above 599. It ends without a failure when the client has gone.

## Failures

A request that Mettle or fetch refuses raises a failure. Its `data` is their error text, and its
message adds the function name in front. These are the texts:

- `"bad URL"` for an address that is not an absolute `http` or `https` address with a host.
- `"connect failed: "` and the reason, such as `connection refused`, when no connection opens.
- `"timed out"` and `"connection closed early"` for an answer that stops coming or ends before
  its body is complete.
- `"malformed start line"`, `"bad status code"`, `"bad Content-Length"`,
  `"bad chunked framing"` and `"too many headers"` for an answer that does not follow HTTP.
- `"body too large"` and `"bad gzip or deflate data"` for a body over the limit and a body that
  does not decode.
- `"Content-Length, Transfer-Encoding and Connection are set by the client"` for a request that
  passes one of those headers.
- `"too many redirects"`, `"redirect from https to http refused"` and `"bad redirect location"`
  when `"redirects"` allows redirects.
- `"TLS handshake failed: "` and `"certificate refused: "` with the reason for an `https`
  address.

`http.accept` raises the failures of [net](net.md) with the data `"timeout"` when the server has
a timeout that runs out and `"io"` for a system error. A client that closes or stalls before its
request is complete does not stop `http.accept`: it waits for the next request.

## A server and a client

```assay
use http
use net

let server = http.listen(0)
let port = net.local_addr(server)["port"]

fn serve(listener: int) -> nil {
    let request = http.accept(listener)
    let name = request["query"]["name"] ?? "world"
    http.reply(request, 200, ["Content-Type": "text/plain"], "hello " + name)
}

let task = spawn serve(server)
let reply = http.get("http://127.0.0.1:{port}/greet?name=Ann")
task.wait()
print(reply["status"], reply["headers"]["content-type"], reply["body"])
print(reply["headers"])
net.close(server)
```

```output
200 text/plain hello Ann
["content-type": "text/plain", "connection": "close", "content-length": "9"]
```

- `http.listen(0)` picks a free port, and `net.local_addr(server)["port"]` reads it.
- `serve` accepts one request and replies with the name from its query. `spawn serve(server)`
  runs it as a task, because one program cannot wait in `http.accept` and call `http.get` at
  the same time.
- `http.get` sends `GET /greet?name=Ann`. Its answer is the map that the first `print` shows
  from `"status"`, the header `content-type` and `"body"`.
- The second `print` shows the headers of the answer. The reply added `connection` and
  `content-length`, and `9` is the length of `hello Ann`.

## A request by hand

```assay
use http
use net

let server = http.listen(0)
let port = net.local_addr(server)["port"]

let client = net.connect("127.0.0.1", port)
net.send_all(client, "POST /greet?lang=en HTTP/1.1\r\nHost: here\r\nContent-Length: 4\r\n\r\nAnn!")

let request = http.accept(server)
print(request["method"], request["path"], request["query"], request["body"])
http.reply(request, 200, ["Content-Type": "text/plain"], "hello " + request["body"])
for line in net.recv(client).split("\r\n") {
    print(line)
}

net.close(client)
net.close(server)
```

```output
POST /greet ["lang": "en"] Ann!
HTTP/1.1 200 OK
content-type: text/plain
connection: close
content-length: 10

hello Ann!
```

- `net.send_all` writes a request into the connection with the head, the blank line and a body
  of 4 bytes.
- `http.accept` reads it and returns the map. The first `print` shows the method, the path, the
  decoded query and the body.
- `http.reply` writes the answer and closes the connection of the request.
- `net.recv(client)` reads the answer, and `split("\r\n")` breaks it into its lines. The loop
  prints them: the status line, the three headers, the empty line and the body.

## Failures of the client

```assay
use http
use net

let idle = net.listen(0)
let port = net.local_addr(idle)["port"]
net.close(idle)
print(try http.get("http://127.0.0.1:{port}/") catch e { e.data })
print(try http.get("ftp://host/") catch e { e.data })
print(try http.get("http://127.0.0.1:{port}/", ["Content-Length": "9"]) catch e { e.data })
print(try http.get("HTTP://127.0.0.1:{port}/") catch e { e.message })
```

```output
connect failed: connection refused
bad URL
Content-Length, Transfer-Encoding and Connection are set by the client
http.get: connect failed: connection refused
```

- `net.listen(0)` takes a free port and `net.close(idle)` frees it, so nothing listens there.
- The first `http.get` cannot connect. The `data` of its failure is the text on line 1.
- `ftp://host/` is not an `http` address, so the `data` is `bad URL` on line 2.
- A `Content-Length` in `headers` is refused, which is line 3.
- `HTTP://` in capitals is an `http` address. The client tries to connect, and the message on
  line 4 shows the function name with the same text as line 1.

A client calls `http.get` against the address of a server that runs in another program.

```text
let reply = http.get("http://127.0.0.1:8080/greet?lang=en")
print(reply["status"], reply["body"])
```
