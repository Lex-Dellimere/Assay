`serves a few routes with the http module so that the http client can be tried on it`

def http = import "http", net = import "net", os = import "os", json = import "json";

def server = http.listen(num(os.args()[0]));
net.timeout(server, 15);

loop (nil; true; nil) {
    def asked = try http.accept(server) catch (e) nil;
    cond { ?asked: { break; } }
    def path = asked["path"];
    cond {
        path == "/hi": { http.reply(asked, 200, ["Content-Type": "text/plain"], "hi"); },
        path == "/echo": {
            def type_header = asked["headers"]["content-type"] ?? "none";
            def extra = ["x-type": type_header, "x-method": asked["method"]];
            http.reply(asked, 201, extra, asked["body"]);
        },
        path == "/query": { http.reply(asked, 200, nil, json.text(asked["query"])); },
        path == "/headers": { http.reply(asked, 200, nil, json.text(asked["headers"])); },
        path == "/empty": { http.reply(asked, 204, nil); },
        path == "/quit": { http.reply(asked, 200, nil, "bye"); break; },
        else: { http.reply(asked, 404, nil, "no " + path); }
    }
}
