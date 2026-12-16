# serves a few routes with the http module so that the http client can be tried on it
use http
use net
use env
use json

let server = http.listen(num(env.args()[0]))
net.set_timeout(server, 15000)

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
