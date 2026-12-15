# the url module cuts a url into parts and puts it back together

let url = import "url"

let full = url.parse("http://ann:pw@example.com:8080/a/b%20c?x=1&y=a%20b+c&z#top")
assert(full["scheme"] == "http" and full["user"] == "ann:pw", "Expected a scheme and a user")
assert(full["host"] == "example.com" and full["port"] == 8080, "Expected a host and a port")
assert(full["path"] == "/a/b%20c" and full["fragment"] == "top", "Expected a raw path")
assert(full["query"].keys().join(",") == "x,y,z", "Expected the names in order")
assert(full["query"]["y"] == "a b c" and full["query"]["z"] == "", "Expected decoded values")
assert(full.keys().join(",") == "scheme,user,host,port,path,query,fragment", "Expected 7 keys")

let bare = url.parse("/just/a/path")
assert(
    bare["scheme"] == nil and bare["user"] == nil and bare["host"] == nil and bare["port"] == nil,
    "Expected nil parts"
)
assert(bare["path"] == "/just/a/path" and len(bare["query"]) == 0, "Expected a path and no query")
assert(bare["fragment"] == nil, "Expected no fragment")
assert(url.parse("mailto:a@b.c")["path"] == "a@b.c", "Expected a scheme without a host")
assert(url.parse("mailto:a@b.c")["scheme"] == "mailto", "Expected the scheme mailto")
assert(url.parse("file:///etc/hosts")["host"] == "", "Expected an empty host")
assert(
    url.parse("//h/p")["host"] == "h" and url.parse("//h/p")["scheme"] == nil,
    "Expected no scheme"
)
assert(
    url.parse("http://h")["path"] == "" and url.parse("http://h")["port"] == nil,
    "Expected no path"
)
assert(url.parse("http://h:/")["port"] == nil, "Expected an empty port to be nil")
assert(url.parse("http://[::1]:80/")["host"] == "[::1]", "Expected an address in brackets")
assert(url.parse("http://[::1]:80/")["port"] == 80, "Expected a port after brackets")
assert(
    url.parse("a:b")["scheme"] == "a" and url.parse("1a:b")["scheme"] == nil,
    "Expected scheme rules"
)
assert(url.parse("x?a=1&a=2")["query"]["a"] == "2", "Expected the last value to win")
assert(url.parse("x?%41%3d=%26")["query"]["A="] == "&", "Expected escapes in a query")
assert(url.parse("x#a?b")["fragment"] == "a?b", "Expected the first # to end the query")

assert(url.escape("a b/é~") == "a%20b%2F%C3%A9~", "Expected an escaped text")
assert(url.escape("AZaz09-._~") == "AZaz09-._~" and url.escape("") == "", "Expected plain bytes")
assert(url.unescape("a%20b%2fx%C3%A9") == "a b/x\xC3\xA9", "Expected an unescaped text")
assert(url.unescape("a+b") == "a+b", "Expected a plus to stay")
check all s: str -> url.unescape(url.escape(s)) == s

fn same(text: str) -> bool { url.text(url.parse(text)) == text }
assert(same("http://ann@example.com:8080/a/b?x=1&y=a%20b#top"), "Expected a round trip")
assert(same("mailto:a@b.c") and same("/p?q=1"), "Expected two round trips")
assert(same("file:///etc/hosts"), "Expected a file url to round trip")
assert(same("http://[::1]:80/") and same("x#") and same("//h"), "Expected 3 more round trips")
assert(url.text(["scheme": "http", "host": "h", "port": 81]) == "http://h:81", "Expected a url")
assert(url.text([:]) == "" and url.text(["path": "a b"]) == "a b", "Expected few parts")
assert(url.text(["a": 1, "b": "x"]) == "", "Expected other keys to count for nothing")
let query = ["a b": "c&d", "e": ""]
assert(
    url.text(["host": "h", "path": "/", "query": query]) == "//h/?a%20b=c%26d&e=",
    "Expected an escaped query"
)

fn reason(text: str) -> any { try url.parse(text) catch e { e.message } }
fn kind(text: str) -> any { try url.parse(text) catch e { e.data } }
assert(kind("a b") == "syntax" and kind("a\n") == "syntax", "Expected a space to fail")
assert(
    reason("http://h/a b") == "url.parse: a space or control byte at byte 10",
    "Expected the place of a space"
)
assert(kind("http://h:99999/") == "syntax", "Expected a big port to fail")
assert(reason("http://h:65536/") == "url.parse: the port is too big", "Expected a port limit")
assert(url.parse("http://h:65535/")["port"] == 65535, "Expected the highest port")
assert(reason("http://h:x/") == "url.parse: the port is not a number", "Expected a bad port")
assert(kind("http://a@b@c/") == "syntax", "Expected two @ to fail")
assert(kind("http://[::1/") == "syntax", "Expected an open bracket to fail")
assert(kind("http://[::1]x/") == "syntax", "Expected text after brackets to fail")
assert(kind("?a=%zz") == "syntax" and kind("?a=%4") == "syntax", "Expected a bad escape to fail")
assert(
    try url.unescape("%") catch e { e.message } == "url.unescape: bad % escape at byte 0",
    "Expected an unescape failure"
)
