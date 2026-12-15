# reads and writes the parts of a url

let string = import "string"

let hex_digits = "0123456789ABCDEF"

fn hex_value(b: int) -> int? {
    when {
        b >= '0' and b <= '9' -> b - '0'
        b >= 'a' and b <= 'f' -> b - 'a' + 10
        b >= 'A' and b <= 'F' -> b - 'A' + 10
        else -> nil
    }
}

fn is_plain(b: int) -> bool {
    let letter = b >= 'a' and b <= 'z' or b >= 'A' and b <= 'Z'
    return letter or b >= '0' and b <= '9' or b == '-' or b == '.' or b == '_' or b == '~'
}

fn escape(text: str) -> str {
    let out = []
    for b in text {
        when {
            is_plain(b) -> { out.push(b) }
            else -> { out.push('%', hex_digits[b >> 4], hex_digits[b & 15]) }
        }
    }
    return string.from_bytes(out)
}

fn decode(text: str, who: str) -> str {
    let n = len(text)
    let out = []
    var i = 0
    for i < n {
        when {
            text[i] == '%' -> {
                let hi = when { i + 2 < n -> hex_value(text[i + 1]), else -> nil }
                let lo = when { i + 2 < n -> hex_value(text[i + 2]), else -> nil }
                when { hi == nil or lo == nil -> {
                    error("{who}: bad % escape at byte {i}", "syntax")
                } }
                out.push(hi * 16 + lo)
                i += 3
            }
            else -> { out.push(text[i]); i += 1 }
        }
    }
    return string.from_bytes(out)
}

fn unescape(text: str) -> str { decode(text, "url.unescape") }

fn cut(text: str, mark: str) -> array {
    let at = text.find(mark)
    return when { at == nil -> [text, nil], else -> [
        text.slice(0, at),
        text.slice(at + len(mark))
    ] }
}

fn fail(why: str) -> nil { error("url.parse: " + why, "syntax") }

fn parse_query(text: str) -> map {
    let out = [:]
    for pair in text.split("&") {
        when {
            len(pair) > 0 -> {
                let [key, value] = cut(pair, "=")
                let name = decode(key.replace("+", " "), "url.parse")
                out[name] = decode((value ?? "").replace("+", " "), "url.parse")
            }
        }
    }
    return out
}

fn scheme_end(text: str) -> int? {
    for i, b in text {
        let letter = b >= 'a' and b <= 'z' or b >= 'A' and b <= 'Z'
        let more = b >= '0' and b <= '9' or b == '+' or b == '-' or b == '.'
        when {
            b == ':' -> { return when { i > 0 -> i, else -> nil } }
            not letter and (i == 0 or not more) -> { return nil }
        }
    }
    return nil
}

fn port_number(digits: str) -> int? {
    for b in digits {
        when { b < '0' or b > '9' -> { fail("the port is not a number") } }
    }
    when { len(digits) > 5 or len(digits) > 0 and num(digits) > 65535 -> {
        fail("the port is too big")
    } }
    return when { len(digits) == 0 -> nil, else -> num(digits) }
}

fn split_authority(auth: str) -> array {
    let pieces = auth.split("@")
    when { len(pieces) > 2 -> { fail("more than one @ in the host") } }
    let user = when { len(pieces) == 2 -> pieces[0], else -> nil }
    let place = pieces[len(pieces) - 1]
    let close = place.find("]")
    when {
        place.starts("[") -> {
            when { close == nil -> { fail("a [ has no ]") } }
            let rest = place.slice(close + 1)
            when { len(rest) > 0 and rest[0] != ':' -> { fail("text after the ]") } }
            return [user, place.slice(0, close + 1), port_number(rest.slice(1))]
        }
    }
    let [host, port] = cut(place, ":")
    return [user, host, port_number(port ?? "")]
}

fn scan(text: str) -> nil {
    for i, b in text {
        when {
            b <= 32 or b == 127 -> { fail("a space or control byte at byte {i}") }
        }
    }
}

fn parse(text: str) -> map {
    scan(text)
    let [rest, fragment] = cut(text, "#")
    let [body, query] = cut(rest, "?")
    let colon = scheme_end(body)
    let scheme = when { colon == nil -> nil, else -> body.slice(0, colon) }
    let tail = when { colon == nil -> body, else -> body.slice(colon + 1) }
    let has_auth = tail.starts("//")
    let after = when { has_auth -> tail.slice(2), else -> tail }
    let slash = after.find("/")
    let auth = when { not has_auth -> nil, slash == nil -> after, else -> after.slice(0, slash) }
    let path = when { not has_auth -> tail, slash == nil -> "", else -> after.slice(slash) }
    let [user, host, port] = when {
        auth == nil -> [nil, nil, nil]
        else -> split_authority(auth)
    }
    return [
        "scheme": scheme,
        "user": user,
        "host": host,
        "port": port,
        "path": path,
        "query": parse_query(query ?? ""),
        "fragment": fragment
    ]
}

fn maybe(v: any, kind: str) -> bool { v == nil or type(v) == kind }

fn whole_port(v: any) -> bool {
    v == nil or type(v) == "number" and v == (v | 0) and v >= 0 and v <= 65535
}

fn strings(items: array) -> bool { items.all(fn (v) { type(v) == "string" }) }

type valid = map where is_valid(it)

fn is_valid(parts: map) -> bool {
    let query = parts["query"]
    let pairs = maybe(query, "map") and (query == nil or strings(query.keys()) and strings(
        query.values()
    ))
    return maybe(parts["scheme"], "string") and maybe(parts["user"], "string") and
        maybe(parts["host"], "string") and maybe(parts["path"], "string") and
        maybe(parts["fragment"], "string") and whole_port(parts["port"]) and pairs
}

fn write(parts: valid) -> str {
    let scheme = parts["scheme"], user = parts["user"], host = parts["host"]
    let port = parts["port"], query = parts["query"], fragment = parts["fragment"]
    let head = when { scheme == nil -> "", else -> scheme + ":" }
    let at = when { user == nil -> "", else -> user + "@" }
    let colon = when { port == nil -> "", else -> ":" + str(port) }
    let auth = when { host == nil -> "", else -> "//" + at + host + colon }
    let pairs = []
    when { query != nil -> { for k, v in query { pairs.push(escape(k) + "=" + escape(v)) } } }
    let search = when { len(pairs) == 0 -> "", else -> "?" + pairs.join("&") }
    let hash = when { fragment == nil -> "", else -> "#" + fragment }
    return head + auth + (parts["path"] ?? "") + search + hash
}

new nil { parse: parse, text: write, escape: escape, unescape: unescape }
