# serves a few routes with the http module so that the http client can be tried on it

let http = import "http", net = import "net", os = import "os", json = import "json"

let server = http.listen(num(os.args()[0]))
net.timeout(server, 15)

for {
    let asked = try http.accept(server) catch e { nil }
    when { asked == nil -> { break } }
    let path = asked["path"]
    when {
        path == "/hi" -> { http.reply(asked, 200, ["Content-Type": "text/plain"], "hi") }
        path == "/echo" -> {
            let type_header = asked["headers"]["content-type"] ?? "none"
            let extra = ["x-type": type_header, "x-method": asked["method"]]
            http.reply(asked, 201, extra, asked["body"])
        }
        path == "/query" -> { http.reply(asked, 200, nil, json.text(asked["query"])) }
        path == "/headers" -> { http.reply(asked, 200, nil, json.text(asked["headers"])) }
        path == "/empty" -> { http.reply(asked, 204, nil) }
        path == "/quit" -> { http.reply(asked, 200, nil, "bye"); break }
        else -> { http.reply(asked, 404, nil, "no " + path) }
    }
}
