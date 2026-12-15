`a connection that was closed`

def net = import "net";

def server = net.listen(0);
def client = net.connect("127.0.0.1", net.port(server));
net.close(client);
net.write(client, "text");
