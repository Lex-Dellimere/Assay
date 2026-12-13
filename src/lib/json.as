`reads json text into values and writes values as json text`

def parse = fun (text: str) -> {
    var pos = 0, depth = 0;
    def n = #text;
    def fail = fun (why) -> error(fmt("json.parse: ? at byte ?", why, pos), "syntax");
    def skip = fun () -> { pos = _skip(text, pos); };
    def hex4 = fun () -> {
        def code = num("0x" + text.slice(pos, pos + 4));
        cond { ?code || pos + 4 > n: { fail("a \\u escape needs four hex digits"); } }
        pos += 4;
        ret code;
    };
    def escape = fun () -> {
        def b = text[pos + 1];
        pos += 2;
        cond { b != 'u': { ret _unescape(b) ?? fail("unknown escape"); } }
        var code = hex4();
        cond {
            code >= 0xD800 && code < 0xDC00 && text.slice(pos, pos + 2) == "\\u": {
                pos += 2;
                code = 0x10000 + (code - 0xD800) * 1024 + (hex4() - 0xDC00);
            }
        }
        ret _utf8(code);
    };
    def text_value = fun () -> {
        pos += 1;
        var start = pos, parts = nil;
        loop (nil; true; nil) {
            pos = _scan(text, pos);
            cond { pos >= n: { fail("a string does not end"); } }
            cond { text[pos] == '"': { break; } }
            parts = parts ?? [];
            parts.push(text.slice(start, pos));
            cond { pos + 1 >= n: { fail("a string does not end"); } }
            parts.push(escape());
            start = pos;
        }
        pos += 1;
        cond { ?parts: { ret text.slice(start, pos - 1); } }
        ret parts.push(text.slice(start, pos - 1)).join();
    };
    def number = fun () -> {
        def start = pos;
        pos = _number_end(text, pos);
        ret num(text.slice(start, pos)) ?? fail("bad number");
    };
    def word = fun (name, gives) -> {
        cond { text.slice(pos, pos + #name) != name: { fail("unknown word"); } }
        pos += #name;
        ret gives;
    };
    var value = nil;
    def nest = fun () -> {
        depth += 1;
        cond { depth > 200: { fail("nested too deeply"); } }
        def inner = value();
        depth -= 1;
        ret inner;
    };
    def items = fun () -> {
        def out = [];
        pos += 1;
        skip();
        cond { pos < n && text[pos] == ']': { pos += 1; ret out; } }
        loop (nil; true; nil) {
            out.push(nest());
            skip();
            cond { pos >= n: { fail("an array does not end"); } }
            def b = text[pos];
            pos += 1;
            cond {
                b == ']': { ret out; },
                b != ',': { fail("expected ',' or ']'"); }
            }
        }
    };
    def entries = fun () -> {
        def out = [:];
        pos += 1;
        skip();
        cond { pos < n && text[pos] == '}': { pos += 1; ret out; } }
        loop (nil; true; nil) {
            skip();
            cond { pos >= n || text[pos] != '"': { fail("expected a key in quotes"); } }
            def key = text_value();
            skip();
            cond { pos >= n || text[pos] != ':': { fail("expected ':' after a key"); } }
            pos += 1;
            out[key] = nest();
            skip();
            cond { pos >= n: { fail("an object does not end"); } }
            def b = text[pos];
            pos += 1;
            cond {
                b == '}': { ret out; },
                b != ',': { fail("expected ',' or '}'"); }
            }
        }
    };
    value = fun () -> {
        skip();
        cond { pos >= n: { fail("the text ends early"); } }
        def b = text[pos];
        ret cond {
            b == '{': entries(),
            b == '[': items(),
            b == '"': text_value(),
            b == 't': word("true", true),
            b == 'f': word("false", false),
            b == 'n': word("null", nil),
            b == '-' || (b >= '0' && b <= '9'): number(),
            else: fail("unexpected byte")
        };
    };
    def result = value();
    skip();
    cond { pos < n: { fail("text after the value"); } }
    ret result;
};

def refuse = fun (why) -> error("json.text: " + why, "bad_value");

def write = fun (v, out, indent, depth) -> {
    def kind = type(v);
    def gap = cond { indent > 0: "\n" + " ".repeat(indent * depth), else: "" };
    def inner = cond { indent > 0: gap + " ".repeat(indent), else: "" };
    var first = true;
    cond {
        kind == "nil": { out.push("null"); },
        kind == "boolean": { out.push(str(v)); },
        kind == "string": { out.push(_quote(v)); },
        kind == "number": {
            cond { v != v || v - v != 0: { refuse("cannot write " + str(v)); } }
            out.push(str(v));
        },
        kind == "array": {
            out.push("[");
            for (item in v) {
                out.push(cond { first: inner, else: "," + inner });
                first = false;
                write(item, out, indent, depth + 1);
            }
            out.push(cond { first: "]", else: gap + "]" });
        },
        kind == "map": {
            out.push("{");
            for (key, item in v) {
                cond { type(key) != "string": { refuse("a key must be a string"); } }
                out.push(cond { first: inner, else: "," + inner });
                first = false;
                out.push(_quote(key));
                out.push(cond { indent > 0: ": ", else: ":" });
                write(item, out, indent, depth + 1);
            }
            out.push(cond { first: "}", else: gap + "}" });
        },
        else: { refuse("cannot write " + kind); }
    }
};

new nil {
    parse: parse,
    text: fun (v, indent: int = 0) -> {
        def out = [];
        write(v, out, indent, 0);
        ret out.join();
    }
};
