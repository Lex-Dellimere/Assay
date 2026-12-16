# the url module cuts a url into parts and puts it back together
use url

let full = url.parse("http://ann:pw@example.com:8080/a/b%20c?x=1&y=a%20b+c&z#top")
assert(full["scheme"] == "http" and full["user"] == "ann:pw", "Expected a scheme and a user")
assert(full["host"] == "example.com" and full["port"] == 8080, "Expected a host and a port")
assert(full["path"] == "/a/b%20c" and full["fragment"] == "top", "Expected a raw path")
assert(full["query"].keys().join(",") == "x,y,z", "Expected the names in order")
assert(full["query"]["y"] == "a b c" and full["query"]["z"] == "", "Expected decoded values")
assert(full.keys().join(",") == "scheme,user,host,port,path,query,fragment", "Expected 7 keys")

let bare = url.parse("http://h")
assert(bare["user"] == nil and bare["fragment"] == nil, "Expected nil parts")
assert(bare["port"] == 80 and bare["path"] == "/", "Expected the port and the path to default")
assert(len(bare["query"]) == 0, "Expected no query")
assert(url.parse("https://h")["port"] == 443, "Expected 443 for https")
assert(url.parse("ws://h")["port"] == 80 and url.parse("wss://h")["port"] == 443, "Expected ws")
assert(url.parse("http://h:/")["port"] == 80, "Expected an empty port to be the default")
assert(url.parse("http://h:65535/")["port"] == 65535, "Expected the highest port")
assert(url.parse("http://@h/")["user"] == nil, "Expected an empty user to be nil")
assert(url.parse("http://[::1]:81/")["host"] == "::1", "Expected an address without brackets")
assert(url.parse("http://[::1]:81/")["port"] == 81, "Expected a port after brackets")
assert(url.parse("http://h/x?a=1&a=2")["query"]["a"] == "2", "Expected the last value to win")
assert(url.parse("http://h/?%41%3d=%26")["query"]["A="] == "&", "Expected escapes in a query")
assert(url.parse("http://h/#a?b")["fragment"] == "a?b", "Expected the first # to end the query")

let capital = url.parse("HTTP://Example.COM/Path")
assert(capital["scheme"] == "HTTP" and capital["host"] == "Example.COM", "Expected the text as is")
assert(url.parse("Https://h")["port"] == 443, "Expected 443 for Https")
assert(url.parse("WSS://h/x")["path"] == "/x", "Expected a path after WSS")

assert(url.escape("a b/é~") == "a%20b%2F%C3%A9~", "Expected an escaped text")
assert(url.escape("AZaz09-._~") == "AZaz09-._~" and url.escape("") == "", "Expected plain bytes")
assert(url.unescape("a%20b%2fx%C3%A9") == "a b/x\xC3\xA9", "Expected an unescaped text")
assert(url.unescape("a+b") == "a+b" and url.unescape("") == "", "Expected a plus to stay")
check all s: str -> url.unescape(url.escape(s)) == s

let pairs = url.query("a=1&b=%41+c&a=2&flag&&=x")
assert(pairs.keys().join(",") == "a,b,flag,", "Expected the names in order")
assert(pairs["a"] == "2" and pairs["b"] == "A c" and pairs["flag"] == "", "Expected the values")
assert(pairs[""] == "x" and len(url.query("")) == 0, "Expected an empty name and an empty query")

fn same(text: str) -> bool { url.text(url.parse(text)) == text }
assert(same("http://ann@example.com:8080/a/b?x=1&y=a%20b#top"), "Expected a round trip")
assert(same("https://h:443/") and same("http://[::1]:80/p"), "Expected two round trips")
assert(url.text(["scheme": "http", "host": "h", "port": 81]) == "http://h:81", "Expected a url")
assert(url.text([:]) == "" and url.text(["path": "a b"]) == "a b", "Expected few parts")
assert(url.text(["a": 1, "b": "x"]) == "", "Expected other keys to count for nothing")
assert(url.text(["scheme": "mailto", "path": "a@b.c"]) == "mailto:a@b.c", "Expected no host")
assert(url.text(["host": "::1", "path": "/"]) == "//[::1]/", "Expected brackets for an address")
let query = ["a b": "c&d", "e": ""]
assert(
    url.text(["host": "h", "path": "/", "query": query]) == "//h/?a%20b=c%26d&e=",
    "Expected an escaped query"
)
let parts = url.parse("http://h/p?q=1")
parts["query"]["q"] = "2 3"
assert(url.text(parts) == "http://h:80/p?q=2%203", "Expected a changed query")

fn reason(f: fn) -> any { try f() catch e { [e.message, e.data] } }
assert(
    reason(fn () { url.parse("a b") }) == ["url.parse: bad URL", "bad URL"],
    "Expected a space to fail"
)
for bad in [
    "http://h/a b", "a\n", "/just/a/path", "mailto:a@b.c", "file:///etc/hosts", "//h/p", "http://",
    "http:/h", "ftp://h/", "http://h:0/", "http://h:65536/", "http://h:99999/", "http://h:x/",
    "http://[::1/", "http://[::1]x/", "http://h x/"
] {
    assert(reason(fn () { url.parse(bad) })[1] == "bad URL", "Expected " + bad + " to fail")
}
assert(
    reason(fn () { url.parse("http://h/?a=%zz") }) ==
        ["url.parse: bad percent escape", "bad percent escape"],
    "Expected a bad escape in a query to fail"
)
assert(reason(fn () { url.query("a=%4") })[1] == "bad percent escape", "Expected a short escape")
assert(
    reason(fn () { url.unescape("%") }) ==
        ["url.unescape: bad percent escape", "bad percent escape"],
    "Expected an unescape failure"
)
assert(reason(fn () { url.unescape("a%zz") })[1] == "bad percent escape", "Expected a bad escape")
