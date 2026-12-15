# http

`def http = import "http";`

HTTP/1.1 over [net](net.md). Each exchange uses one connection, which closes when the answer ends.

## Client

An address is `http://host:port/path?query`. The port is 80 when left out, and the path is `/`.

- `http.get(address, headers)` sends a GET request.
- `http.post(address, body, headers)` sends a POST request with `body`.
- `http.request(options)` sends the request that the map `options` describes. `"url"` is the
  address. `"method"` is `"GET"` when left out. `"headers"` is a map of names to string values,
  and `"body"` is a string. Only `"url"` is required.

`headers` may be left out. Each function returns a map with `"status"`, the status code as a
number, `"headers"`, a map with lower case names, and `"body"`, a string. A header that occurs
more than once becomes one value, with the parts joined by `", "`. An answer to a `HEAD`
request, and one with status 1xx, 204 or 304, has the body `""`. A body may end with the
connection, have a `Content-Length` or be chunked.

The request carries `Host` and `Connection: close`, and `Content-Length` when it has a body.
A header in `headers` replaces a header of the same name. A status other than 2xx is an answer,
and so is a redirect, which the client does not follow. A request waits at most 30 seconds for
each read.

## Server

- `http.listen(port, host)` starts a server and returns it. `host` is `"127.0.0.1"` when left
  out. The server is a listener of [net](net.md), so `net.port` and `net.close` take it.
- `http.accept(server)` waits for a request and returns a map with `"method"`, `"path"`,
  `"query"`, `"headers"` and `"body"`. `"path"` keeps its escapes. `"query"` is the decoded map of
  [url](url.md). `"headers"` has lower case names. A request that is not well formed gets the
  answer 400 and `http.accept` waits for the next one. A request body above 16 megabytes is not
  well formed. A request with `Expect: 100-continue` gets the answer 100 before its body is read.
- `http.reply(request, status, headers, body)` answers a request that `http.accept` returned,
  and closes its connection. `headers` may be `nil` and `body` may be left out. The reply adds
  `Content-Length` and `Connection: close`. A reply to a `HEAD` request and one with status
  1xx, 204 or 304 sends no body.

`http.reply` raises a fault for a request that was answered already, and for a status below 100
or above 599. It ends without a failure when the client has gone.

## Failures

- `"no_tls"` for an address that starts with `https`.
- `"syntax"` for an address that is not an `http` address with a host, and for an answer that
  does not follow HTTP, such as a bad status line, a bad `Content-Length` or a bad chunk.
- The failures of [net](net.md): `"refused"`, `"not_found"`, `"timeout"`, `"closed"` and
  `"io"`. An answer that ends before its body is complete has the data `"closed"`.

## Example

```assay
def http = import "http", net = import "net";

def server = http.listen(0);
def port = net.port(server);

def client = net.connect("127.0.0.1", port);
net.write(client, "POST /greet?lang=en HTTP/1.1\r\nContent-Length: 4\r\n\r\nAnn!");

def request = http.accept(server);
printf("? ? ? ?\n", request["method"], request["path"], request["query"], request["body"]);
http.reply(request, 200, ["Content-Type": "text/plain"], "hello " + request["body"]);
printf("?\n", net.read(client).split("\r\n"));

net.close(client);
net.close(server);
printf("?\n", try http.get("https://example.com/") catch (e) e.data);
printf("?\n", try http.get("http://127.0.0.1:" + str(port) + "/") catch (e) e.data);
```

A client calls `http.get` against the address of a server that runs in another program.

```text
def reply = http.get("http://127.0.0.1:8080/greet?lang=en");
printf("? ?\n", reply["status"], reply["body"]);
```
