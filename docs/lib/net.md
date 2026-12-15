# net

`def net = import "net";`

A connection is what `net.connect` and `net.accept` return, and a listener is what `net.listen`
returns. Both are numbers that name an open socket. Each function that takes one raises a fault
when it is closed or is not one, or is a listener where a connection is needed or the other way
around.

A host is an IPv4 address such as `"127.0.0.1"` or a name that the system resolves. A port is
a whole number from 0 to 65535.

- `net.connect(host, port)` opens a TCP connection and returns it.
- `net.listen(port, host)` starts listening and returns the listener. `host` is `"127.0.0.1"`
  when left out. Port 0 picks a free port.
- `net.accept(listener)` waits for a connection and returns it.
- `net.read(conn, max)` returns the bytes that arrive next, at most `max` of them and at least
  one. `max` is 65536 when left out. It returns `""` at the end of the stream.
- `net.read_line(conn)` returns the next line without its line break, `\n` or `\r\n`. It returns
  `nil` at the end of the stream, and the text before the end when the last line has no break.
- `net.write(conn, text)` sends all of `text`.
- `net.timeout(x, seconds)` sets how long a read, a write or an accept of the connection or
  listener `x` may wait. `0` means no limit, which is how each socket starts.
- `net.close(x)` closes a connection or a listener.
- `net.port(x)` returns the local port of a connection or a listener.

`net.read` and `net.read_line` share what they have read, so a program can mix them. A client
can connect before the server calls `net.accept`, since the system queues the connection.

## Failures

A failure carries one of these as its data:

- `"refused"` means nothing listens at the address.
- `"not_found"` means the host name does not exist.
- `"timeout"` means a connection, a lookup, a read, a write or an accept took longer than its
  limit. A connection attempt waits 30 seconds.
- `"closed"` means the other side closed the connection or reset it.
- `"io"` stands for any other error of the system, such as a port that is in use.

## Example

```assay
def net = import "net";

def server = net.listen(0);
def client = net.connect("127.0.0.1", net.port(server));
def peer = net.accept(server);
net.timeout(peer, 5);

net.write(client, "ping\nsecond line\n");
printf("? | ?\n", net.read_line(peer), net.read_line(peer));
net.write(peer, "pong");
net.close(peer);
printf("? ?\n", net.read(client), net.read(client) == "");

net.close(client);
net.close(server);
printf("?\n", try net.connect("127.0.0.1", 1) catch (e) e.data);
```
