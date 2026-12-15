`reads and writes the parts of a url`

def string = import "string";

def hex_digits = "0123456789ABCDEF";

def hex_value = fun (b: int) -> cond {
    b >= '0' && b <= '9': b - '0',
    b >= 'a' && b <= 'f': b - 'a' + 10,
    b >= 'A' && b <= 'F': b - 'A' + 10,
    else: nil
};

def is_plain = fun (b: int): bool -> {
    def letter = (b >= 'a' && b <= 'z') || (b >= 'A' && b <= 'Z');
    ret letter || (b >= '0' && b <= '9') || b == '-' || b == '.' || b == '_' || b == '~';
};

def escape = fun (text: str): str -> {
    def out = [];
    for (b in text) {
        cond {
            is_plain(b): { out.push(b); },
            else: { out.push('%', hex_digits[b >> 4], hex_digits[b & 15]); }
        }
    }
    ret string.from_bytes(out);
};

def decode = fun (text: str, who: str): str -> {
    def n = #text;
    def out = [];
    var i = 0;
    loop (nil; i < n; nil) {
        cond {
            text[i] == '%': {
                def hi = cond { i + 2 < n: hex_value(text[i + 1]), else: nil };
                def lo = cond { i + 2 < n: hex_value(text[i + 2]), else: nil };
                cond { ?hi || ?lo: { error(fmt("?: bad % escape at byte ?", who, i), "syntax"); } }
                out.push(hi * 16 + lo);
                i += 3;
            },
            else: { out.push(text[i]); i += 1; }
        }
    }
    ret string.from_bytes(out);
};

def unescape = fun (text: str): str -> decode(text, "url.unescape");

def cut = fun (text: str, mark: str): array -> {
    def at = text.find(mark);
    ret cond { ?at: [text, nil], else: [text.slice(0, at), text.slice(at + #mark)] };
};

def fail = fun (why: str) -> error("url.parse: " + why, "syntax");

def parse_query = fun (text: str): map -> {
    def out = [:];
    for (pair in text.split("&")) {
        cond {
            #pair > 0: {
                def [key, value] = cut(pair, "=");
                def name = decode(key.replace("+", " "), "url.parse");
                out[name] = decode((value ?? "").replace("+", " "), "url.parse");
            }
        }
    }
    ret out;
};

def scheme_end = fun (text: str) -> {
    for (i, b in text) {
        def letter = (b >= 'a' && b <= 'z') || (b >= 'A' && b <= 'Z');
        def more = (b >= '0' && b <= '9') || b == '+' || b == '-' || b == '.';
        cond {
            b == ':': { ret cond { i > 0: i, else: nil }; },
            !letter && (i == 0 || !more): { ret nil; }
        }
    }
    ret nil;
};

def port_number = fun (digits: str) -> {
    for (b in digits) {
        cond { b < '0' || b > '9': { fail("the port is not a number"); } }
    }
    cond { #digits > 5 || (#digits > 0 && num(digits) > 65535): { fail("the port is too big"); } }
    ret cond { #digits == 0: nil, else: num(digits) };
};

def split_authority = fun (auth: str): array -> {
    def pieces = auth.split("@");
    cond { #pieces > 2: { fail("more than one @ in the host"); } }
    def user = cond { #pieces == 2: pieces[0], else: nil };
    def place = pieces[#pieces - 1];
    def close = place.find("]");
    cond {
        place.starts("["): {
            cond { ?close: { fail("a [ has no ]"); } }
            def rest = place.slice(close + 1);
            cond { #rest > 0 && rest[0] != ':': { fail("text after the ]"); } }
            ret [user, place.slice(0, close + 1), port_number(rest.slice(1))];
        }
    }
    def [host, port] = cut(place, ":");
    ret [user, host, port_number(port ?? "")];
};

def scan = fun (text: str) -> {
    for (i, b in text) {
        cond {
            b <= 32 || b == 127: { fail(fmt("a space or control byte at byte ?", i)); }
        }
    }
};

def parse = fun (text: str): map -> {
    scan(text);
    def [rest, fragment] = cut(text, "#");
    def [body, query] = cut(rest, "?");
    def colon = scheme_end(body);
    def scheme = cond { ?colon: nil, else: body.slice(0, colon) };
    def tail = cond { ?colon: body, else: body.slice(colon + 1) };
    def has_auth = tail.starts("//");
    def after = cond { has_auth: tail.slice(2), else: tail };
    def slash = after.find("/");
    def auth = cond { !has_auth: nil, ?slash: after, else: after.slice(0, slash) };
    def path = cond { !has_auth: tail, ?slash: "", else: after.slice(slash) };
    def [user, host, port] = cond { ?auth: [nil, nil, nil], else: split_authority(auth) };
    ret [
        "scheme": scheme,
        "user": user,
        "host": host,
        "port": port,
        "path": path,
        "query": parse_query(query ?? ""),
        "fragment": fragment
    ];
};

def maybe = fun (v, kind: str): bool -> ?v || type(v) == kind;

def whole_port = fun (v) -> ?v || (type(v) == "number" && v == (v | 0) && v >= 0 && v <= 65535);

def strings = fun (items: array): bool -> items.all(fun (v) -> type(v) == "string");

def valid = fun (parts: map): bool -> {
    def query = parts["query"];
    def pairs = maybe(query, "map") && (?query || strings(query.keys()) && strings(query.values()));
    ret maybe(parts["scheme"], "string") && maybe(parts["user"], "string")
        && maybe(parts["host"], "string") && maybe(parts["path"], "string")
        && maybe(parts["fragment"], "string") && whole_port(parts["port"]) && pairs;
};

def write = fun (parts: valid): str -> {
    def scheme = parts["scheme"], user = parts["user"], host = parts["host"];
    def port = parts["port"], query = parts["query"], fragment = parts["fragment"];
    def head = cond { ?scheme: "", else: scheme + ":" };
    def at = cond { ?user: "", else: user + "@" };
    def colon = cond { ?port: "", else: ":" + str(port) };
    def auth = cond { ?host: "", else: "//" + at + host + colon };
    def pairs = [];
    cond { !?query: { for (k, v in query) { pairs.push(escape(k) + "=" + escape(v)); } } }
    def search = cond { #pairs == 0: "", else: "?" + pairs.join("&") };
    def hash = cond { ?fragment: "", else: "#" + fragment };
    ret head + auth + (parts["path"] ?? "") + search + hash;
};

new nil { parse: parse, text: write, escape: escape, unescape: unescape };
