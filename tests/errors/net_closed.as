# a connection that was closed

let net = import "net"

let server = net.listen(0)
let client = net.connect("127.0.0.1", net.port(server))
net.close(client)
net.write(client, "text")
