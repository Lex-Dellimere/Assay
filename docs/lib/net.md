# net

`use net`

TCP connections and listeners over Mettle's `std/socket`, `std/dns` and `std/netaddr`. A
function's name is the name of its Mettle function without the prefix: `net.connect` is
`tcp_connect`, `net.listen` is `tcp_listen`, `net.accept` is `sock_accept`, `net.recv` is
`sock_recv`, `net.send_all` is `sock_send_all`, `net.set_timeout` is `sock_set_timeout`,
`net.local_addr` is `sock_local_addr`, `net.resolve` is `net_resolve` and so on. Mettle's API
reference holds the details of each one.

A connection is what `net.connect` and `net.accept` return, and a listener is what `net.listen`
returns. Both are numbers that name an open socket, so a task may hand one to another task. Each
function that takes one raises a fault when it is closed or is not one, or is a listener where a
connection is needed or the other way around.

A host is an IPv4 or IPv6 address such as `"127.0.0.1"` or `"::1"`, or a name that the system
resolves. A port is a whole number from 0 to 65535. Every wait is a whole number of
milliseconds.

## Connections

- `net.connect(host, port, timeout_ms)` opens a TCP connection and returns it. It tries each
  address of the host in turn and shares `timeout_ms`, which is 30000 when left out, between the
  lookup and the attempts.
- `net.listen(port, host)` starts listening and returns the listener. `host` is `"127.0.0.1"`
  when left out. Port 0 picks a free port.
- `net.accept(listener)` waits for a connection and returns it.
- `net.recv(conn, max)` returns the bytes that arrive next, at most `max` of them and at least
  one. `max` is 65536 when left out. It returns `""` at the end of the stream.
- `net.read_line(conn)` returns the next line without its line break, `\n` or `\r\n`. It returns
  `nil` at the end of the stream, and the text before the end when the last line has no break.
- `net.send_all(conn, text)` sends all of `text`.
- `net.shutdown(conn, how)` ends one direction of a connection: 0 stops reading, 1 stops
  writing and 2 stops both. The other direction stays open.
- `net.close(x)` closes a connection or a listener.

`net.recv` and `net.read_line` share what they have read, so a program can mix them. A client
can connect before the server calls `net.accept`, since the system queues the connection.

## Waiting and options

- `net.set_timeout(x, ms)` sets how long a read, a write or an accept of the connection or
  listener `x` may wait. `0` means no limit, which is how each socket starts.
- `net.wait(x, what, ms)` waits up to `ms` for a connection or listener to be ready and returns
  `true` when it is, `false` when the time ran out. `what` is `"read"` for data or a pending
  connection, or `"write"` for room to send. A connection with unread data from an earlier
  `net.recv` or `net.read_line` is ready to read at once.
- `net.set_option(x, name, on)` turns an option on with `true` or off with `false`. `name` is
  `"reuseaddr"`, `"reuseport"`, `"nodelay"`, `"keepalive"`, `"v6only"` or `"broadcast"`.
- `net.local_addr(x)` returns the address of this end as a map with `"host"`, `"port"` and
  `"family"`, which is 4 or 6.
- `net.peer_addr(conn)` returns the address of the other end in the same form.

## Addresses

- `net.resolve(host, want, timeout_ms)` returns the addresses of a host as an array of strings.
  `want` is 4 or 6 to ask for one family and 0 for either, which is 0 when left out.
  `timeout_ms` is 10000 when left out. IPv4 addresses come first.
- `net.addr_parse(text)` reads an IP address without a port, such as `"2001:db8:0:0::1"`, and
  returns a map with `"host"` in its shortest form and `"family"` (the `"port"` is 0).
- `net.split_host_port(text, default_port)` splits `"example.com:80"` or `"[::1]:80"` into a map
  with `"host"` and `"port"` without any lookup. `default_port` is 0 when left out and applies
  when `text` holds no port.
- `net.addr_format(host, port)` returns an address and a port as one string, with brackets
  around an IPv6 address.

## Failures

A failure carries one of these as its data and Mettle's text as its message:

- `"refused"` means nothing listens at the address.
- `"not_found"` means the host name does not exist, or holds no address of the family asked for.
- `"timeout"` means a connection, a lookup, a read, a write or an accept took longer than its
  limit.
- `"closed"` means the other side closed the connection or reset it.
- `"syntax"` means `net.addr_parse`, `net.split_host_port` or `net.addr_format` could not read
  its text.
- `"io"` stands for any other error of the system, such as a port that is in use.

## Example

```assay
use net

let server = net.listen(0)
let client = net.connect("127.0.0.1", net.local_addr(server)["port"])
let peer = net.accept(server)
net.set_timeout(peer, 5000)

net.send_all(client, "ping\nsecond line\n")
print("{net.read_line(peer)} | {net.read_line(peer)}")
net.send_all(peer, "pong")
net.close(peer)
print(net.recv(client), net.recv(client) == "")

net.close(client)
net.close(server)
print(try net.connect("127.0.0.1", 1) catch e { e.data })
```

```output
ping | second line
pong true
refused
```

- `net.listen(0)` starts a listener on a free port, and `net.local_addr(server)["port"]` reads
  the port. `net.connect` and `net.accept` make the two ends of one connection.
- `net.set_timeout(peer, 5000)` makes any wait on `peer` end with a `"timeout"` failure after
  five seconds.
- The first `print` makes line 1. `net.send_all` sends two lines at once, and the two
  `net.read_line` calls take them one at a time.
- `net.send_all(peer, "pong")` answers and `net.close(peer)` ends the connection. The second
  `print` makes line 2: the first `net.recv` returns `"pong"` and the next returns `""`, which is
  the end of the stream.
- Port 1 has no listener, so the last `print` makes line 3, `"refused"`.

## Addresses and lookups

```assay
use net

print(net.addr_parse("2001:db8:0:0::1"))
print(net.split_host_port("[::1]:8080"))
print(net.addr_format("192.0.2.1", 80), net.addr_format("::1", 443))
print(net.resolve("localhost", 4))
print(try net.addr_parse("10.1.2") catch e { e.data })
```

```output
["host": "2001:db8::1", "port": 0, "family": 6]
["host": "::1", "port": 8080]
192.0.2.1:80 [::1]:443
["127.0.0.1"]
syntax
```

- `net.addr_parse` drops the zeros in the middle of the IPv6 address, as the shortest form
  does. Its map holds the port 0 because the text has none. Line 1 shows it.
- `net.split_host_port("[::1]:8080")` takes the brackets off the host and reads the port. It
  makes line 2.
- `net.addr_format` joins the two again. The IPv6 address gets brackets. Line 3 holds both
  results.
- `net.resolve("localhost", 4)` asks for IPv4 addresses only and makes line 4. A name that is
  not an address goes to the system resolver first.
- `"10.1.2"` has three parts, so `net.addr_parse` fails with `"syntax"`, which line 5 shows.

## Half-closing a connection

```assay
use net

let server = net.listen(0)
let client = net.connect("127.0.0.1", net.local_addr(server)["port"])
let peer = net.accept(server)
net.set_timeout(peer, 5000)
net.set_timeout(client, 5000)

print(net.wait(peer, "read", 0))
net.send_all(client, "request")
net.shutdown(client, 1)
print(net.wait(peer, "read", 5000), net.recv(peer), net.recv(peer) == "")
net.send_all(peer, "answer")
print(net.recv(client))

for h in [client, peer, server] { net.close(h) }
```

```output
false
true request true
answer
```

- `net.wait(peer, "read", 0)` asks without waiting. Nothing has arrived, so line 1 is `false`.
- `net.shutdown(client, 1)` tells the peer that no more data comes, and leaves the other
  direction open.
- Line 2 holds three values. `net.wait` returns `true` once the request is there, `net.recv`
  returns it, and the next `net.recv` returns `""` because the client has stopped writing.
- `net.send_all(peer, "answer")` still works, and `net.recv(client)` reads it for line 3.
