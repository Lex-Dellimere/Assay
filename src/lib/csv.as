`reads and writes comma separated values`

def string = import "string";

def separator = fun (s: str) -> #s == 1 && s != "\"" && s != "\n" && s != "\r";

def table = fun (rows: array) -> rows.all(fun (row) -> {
    ret type(row) == "array" && row.all(fun (field) -> type(field) == "string");
});

def fail = fun (why: str, line: int) -> error(fmt("csv.parse: ? at line ?", why, line), "syntax");

`a field in quotes from text[at]: its text, the index after it and the line breaks inside it`
def quoted = fun (text, at, comma, line) -> {
    def bytes = [];
    var i = at + 1, crossed = 0, open = true;
    loop (nil; open; nil) {
        cond { i >= #text: { fail("a quote is never closed", line); } }
        def doubled = text[i] == '"' && i + 1 < #text && text[i + 1] == '"';
        cond {
            text[i] == '"' && !doubled: { open = false; },
            else: {
                cond { text[i] == '\n': { crossed += 1; } }
                bytes.push(text[i]);
            }
        }
        i += cond { doubled: 2, else: 1 };
    }
    cond { i + 1 < #text && text[i] == '\r' && text[i + 1] == '\n': { i += 1; } }
    def stray = i < #text && text[i] != comma && text[i] != '\n';
    cond { stray: { fail("text after a closing quote", line + crossed); } }
    ret [string.from_bytes(bytes), i, crossed];
};

`a field without quotes from text[at], in the same form`
def plain = fun (text, at, comma, line) -> {
    var i = at;
    loop (nil; i < #text && text[i] != comma && text[i] != '\n'; i += 1) {
        cond { text[i] == '"': { fail("a quote inside a field", line); } }
    }
    def cut = i < #text && text[i] == '\n' && i > at && text[i - 1] == '\r';
    ret [text.slice(at, cond { cut: i - 1, else: i }), i, 0];
};

def read = fun (text: str, sep: separator = ","): array -> {
    def rows = [];
    var row = [], at = 0, line = 1, owed = #text > 0;
    loop (nil; owed; nil) {
        def [field, next, crossed] = cond {
            at < #text && text[at] == '"': quoted(text, at, sep[0], line),
            else: plain(text, at, sep[0], line)
        };
        def ended = next >= #text || text[next] == '\n';
        row.push(field);
        cond { ended: { rows.push(row); row = []; } }
        line += crossed + cond { ended: 1, else: 0 };
        at = next + 1;
        owed = !ended || at < #text;
    }
    ret rows;
};

def needs_quotes = fun (field: str, sep: separator): bool -> {
    for (b in field) {
        cond { b == sep[0] || b == '"' || b == '\n' || b == '\r': { ret true; } }
    }
    ret false;
};

def write = fun (rows: table, sep: separator = ","): str -> {
    def lines = [];
    for (row in rows) {
        def fields = row.map(fun (field) -> cond {
            needs_quotes(field, sep): "\"" + field.replace("\"", "\"\"") + "\"",
            else: field
        });
        lines.push(fields.join(sep) + "\n");
    }
    ret lines.join();
};

new nil { parse: read, text: write };
