# a connection that was closed
use net

let server = net.listen(0)
let client = net.connect("127.0.0.1", net.local_addr(server)["port"])
net.close(client)
net.send_all(client, "text")
