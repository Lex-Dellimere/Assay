`makes and answers HTTP/1.1 requests over net`

def net = import "net", url = import "url";

def body_limit = 268435456;
def reasons = [
    200: "OK", 201: "Created", 202: "Accepted", 204: "No Content", 301: "Moved Permanently",
    302: "Found", 304: "Not Modified", 400: "Bad Request", 401: "Unauthorized",
    403: "Forbidden", 404: "Not Found", 405: "Method Not Allowed", 409: "Conflict",
    413: "Payload Too Large", 500: "Internal Server Error", 501: "Not Implemented",
    503: "Service Unavailable"
];
def marks = "!#$%&'*+-.^_`|~".bytes();
def pending = [:];
def refusal = "HTTP/1.1 400 Bad Request\r\ncontent-length: 0\r\nconnection: close\r\n\r\n";

def refuse = fun (who: str, why: str) -> error(who + ": " + why, "syntax");

def is_token = fun (word: str): bool -> {
    for (b in word) {
        def plain = (b >= '0' && b <= '9') || (b >= 'a' && b <= 'z') || (b >= 'A' && b <= 'Z');
        cond { !plain && !marks.has(b): { ret false; } }
    }
    ret #word > 0;
};

def is_clean = fun (word: str): bool -> {
    for (b in word) {
        cond { b == '\r' || b == '\n' || b == 0: { ret false; } }
    }
    ret true;
};

def is_headers = fun (headers: ?map): bool -> {
    cond { ?headers: { ret true; } }
    for (k, v in headers) {
        cond { type(k) != "string" || type(v) != "string": { ret false; } }
        cond { !is_token(k) || !is_clean(v): { ret false; } }
    }
    ret true;
};

def whole = fun (digits: str): ?int -> {
    for (b in digits) {
        cond { b < '0' || b > '9': { ret nil; } }
    }
    ret cond { #digits == 0 || #digits > 12: nil, else: num(digits) };
};

def read_head = fun (conn, who: str) -> {
    def first = net.read_line(conn);
    cond { ?first: { ret nil; } }
    def headers = [:];
    loop (nil; true; nil) {
        def line = net.read_line(conn) ?? error(who + ": the head ends early", "closed");
        cond { #line == 0: { break; } }
        cond { #headers >= 100: { refuse(who, "more than 100 headers"); } }
        def colon = line.find(":");
        cond { ?colon || colon == 0: { refuse(who, "a header line has no name"); } }
        def name = line.slice(0, colon);
        cond { !is_token(name): { refuse(who, "a bad header name"); } }
        def value = line.slice(colon + 1).trim();
        def key = name.lower();
        headers[key] = cond { headers.has(key): headers[key] + ", " + value, else: value };
    }
    ret [first, headers];
};

def read_exact = fun (conn, count: int, who: str): str -> {
    def parts = [];
    var left = count;
    loop (nil; left > 0; nil) {
        def piece = net.read(conn, cond { left > 65536: 65536, else: left });
        cond { #piece == 0: { error(who + ": the body ends early", "closed"); } }
        parts.push(piece);
        left -= #piece;
    }
    ret parts.join();
};

def read_rest = fun (conn, who: str): str -> {
    def parts = [];
    var total = 0;
    loop (nil; true; nil) {
        def piece = net.read(conn);
        cond { #piece == 0: { break; } }
        total += #piece;
        cond { total > body_limit: { error(who + ": the body is too large", "io"); } }
        parts.push(piece);
    }
    ret parts.join();
};

def read_chunks = fun (conn, who: str): str -> {
    def parts = [];
    var total = 0;
    loop (nil; true; nil) {
        def line = net.read_line(conn) ?? error(who + ": the body ends early", "closed");
        def digits = line.split(";")[0].trim();
        def size = cond { #digits == 0 || #digits > 8: nil, else: num("0x" + digits) };
        cond { ?size || size != (size | 0) || size < 0: { refuse(who, "a bad chunk size"); } }
        cond { size == 0: { break; } }
        total += size;
        cond { total > body_limit: { error(who + ": the body is too large", "io"); } }
        parts.push(read_exact(conn, size, who));
        cond { net.read_line(conn) != "": { refuse(who, "a chunk has no line break at its end"); } }
    }
    loop (nil; true; nil) {
        def line = net.read_line(conn) ?? error(who + ": the body ends early", "closed");
        cond { #line == 0: { break; } }
    }
    ret parts.join();
};

def read_body = fun (conn, headers: map, who: str, limit: int): str -> {
    def coding = (headers["transfer-encoding"] ?? "").lower();
    def length = headers["content-length"];
    cond {
        coding == "chunked": { ret read_chunks(conn, who); },
        coding != "": { refuse(who, "an unknown transfer encoding"); },
        ?length: { ret ""; }
    }
    def count = whole(length);
    cond { ?count: { refuse(who, "a bad Content-Length"); } }
    cond { count > limit: { refuse(who, "the body is too large"); } }
    ret read_exact(conn, count, who);
};

def read_response = fun (conn, method: str, who: str): map -> {
    def head = read_head(conn, who) ?? error(who + ": the server closed the connection", "closed");
    def [line, headers] = head;
    def words = line.split(" ");
    cond { #words < 2 || !words[0].starts("HTTP/1."): { refuse(who, "a bad status line"); } }
    def status = whole(words[1]);
    cond { ?status || status < 100 || status > 599: { refuse(who, "a bad status code"); } }
    def empty = method == "HEAD" || status < 200 || status == 204 || status == 304;
    def body = cond {
        empty: "",
        headers.has("transfer-encoding") || headers.has("content-length"): {
            read_body(conn, headers, who, body_limit);
        },
        else: read_rest(conn, who)
    };
    ret ["status": status, "headers": headers, "body": body];
};

def split_address = fun (address: str, who: str): array -> {
    cond {
        address.lower().starts("https:"): { error(who + ": https is not supported", "no_tls"); }
    }
    def parts = url.parse(address);
    cond { parts["scheme"] != "http": { refuse(who, "the address is not an http address"); } }
    def host = parts["host"];
    cond { ?host || #host == 0: { refuse(who, "the address has no host"); } }
    def path = cond { #parts["path"] == 0: "/", else: parts["path"] };
    def target = url.text(["path": path, "query": parts["query"]]);
    ret [host, parts["port"] ?? 80, target];
};

def ask = fun (options: map): map -> {
    def who = "http.request";
    def address = options["url"];
    def method = options["method"] ?? "GET";
    def given = options["headers"];
    def body = options["body"];
    assert(type(address) == "string", "http.request: \"url\" must be a string");
    assert(type(method) == "string" && is_token(method), "http.request: bad \"method\"");
    assert(is_headers(given), "http.request: \"headers\" must be a map of strings");
    assert(?body || type(body) == "string", "http.request: \"body\" must be a string");
    def [host, port, target] = split_address(address, who);
    def out = ["host": cond { port == 80: host, else: host + ":" + str(port) }];
    for (k, v in given ?? [:]) { out[k.lower()] = v; }
    out.remove("transfer-encoding");
    out["connection"] = "close";
    def sends = !?body || method == "POST" || method == "PUT";
    cond { sends: { out["content-length"] = str(#(body ?? "")); } }
    def lines = [method + " " + target + " HTTP/1.1"];
    for (k, v in out) { lines.push(k + ": " + v); }
    def conn = net.connect(host, port);
    net.timeout(conn, 30);
    def result = try {
        net.write(conn, lines.join("\r\n") + "\r\n\r\n" + (body ?? ""));
        read_response(conn, method, who);
    } catch (e) e;
    net.close(conn);
    cond { type(result) == "object": { error(result); } }
    ret result;
};

def listen = fun (port: int, host: str = "127.0.0.1") -> net.listen(port, host);

def read_request = fun (conn): map -> {
    def who = "http.accept";
    def head = read_head(conn, who) ?? error(who + ": the connection closed first", "closed");
    def [line, headers] = head;
    def words = line.split(" ");
    def shaped = #words == 3 && is_token(words[0]) && words[1].starts("/");
    cond { !shaped: { refuse(who, "a bad request line"); } }
    cond { words[2] != "HTTP/1.1" && words[2] != "HTTP/1.0": { refuse(who, "a bad version"); } }
    def target = url.parse(words[1]);
    cond {
        (headers["expect"] ?? "").lower() == "100-continue": {
            net.write(conn, "HTTP/1.1 100 Continue\r\n\r\n");
        }
    }
    def body = read_body(conn, headers, who, 16777216);
    ret [
        "method": words[0],
        "path": target["path"],
        "query": target["query"],
        "headers": headers,
        "body": body
    ];
};

def accept = fun (server: int): map -> {
    loop (nil; true; nil) {
        def conn = net.accept(server);
        net.timeout(conn, 10);
        def got = try read_request(conn) catch (e) e;
        cond {
            type(got) == "map": { pending[got] = conn; ret got; },
            got.data == "syntax": {
                try net.write(conn, refusal) catch (e) nil;
            }
        }
        net.close(conn);
    }
};

def is_pending = fun (request: map): bool -> pending.has(request);

def status_code = fun (status: int): bool -> status >= 100 && status <= 599;

def reply = fun (
    request: is_pending,
    status: status_code,
    headers: is_headers,
    body: str = ""
): nil -> {
    def conn = pending[request];
    pending.remove(request);
    def out = [:];
    for (k, v in headers ?? [:]) { out[k.lower()] = v; }
    def bodiless = status < 200 || status == 204 || status == 304;
    out.remove("transfer-encoding");
    out["connection"] = "close";
    cond {
        bodiless: { out.remove("content-length"); },
        else: { out["content-length"] = str(#body); }
    }
    def lines = ["HTTP/1.1 " + str(status) + " " + (reasons[status] ?? "Status")];
    for (k, v in out) { lines.push(k + ": " + v); }
    def head = lines.join("\r\n") + "\r\n\r\n";
    def sent = cond { bodiless || request["method"] == "HEAD": head, else: head + body };
    net.timeout(conn, 10);
    try net.write(conn, sent) catch (e) nil;
    net.close(conn);
};

new nil {
    get: fun (address: str, headers: ?is_headers = nil) -> {
        ret ask(["method": "GET", "url": address, "headers": headers]);
    },
    post: fun (address: str, body: str, headers: ?is_headers = nil) -> {
        ret ask(["method": "POST", "url": address, "body": body, "headers": headers]);
    },
    request: ask,
    listen: listen,
    accept: accept,
    reply: reply
};
