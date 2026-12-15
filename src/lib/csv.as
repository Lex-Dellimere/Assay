`reads and writes comma separated values`

def string = import "string";

def separator = fun (s: str) -> #s == 1 && s != "\"" && s != "\n" && s != "\r";

def table = fun (rows: array) -> rows.all(fun (row) -> {
    ret type(row) == "array" && row.all(fun (field) -> type(field) == "string");
});

def fail = fun (why: str, line: int) -> error(fmt("csv.parse: ? at line ?", why, line), "syntax");

def read = fun (text: str, sep: separator = ","): array -> {
    def n = #text;
    def comma = sep[0];
    def rows = [];
    var row = [], field = [], i = 0, line = 1, more = n > 0;
    loop (nil; more; nil) {
        field = [];
        cond {
            i < n && text[i] == '"': {
                def opened = line;
                var open = true;
                i += 1;
                loop (nil; open; nil) {
                    cond { i >= n: { fail("a quote is never closed", opened); } }
                    def b = text[i];
                    cond {
                        b == '"' && i + 1 < n && text[i + 1] == '"': { field.push(b); i += 2; },
                        b == '"': { open = false; i += 1; },
                        else: {
                            cond { b == '\n': { line += 1; } }
                            field.push(b);
                            i += 1;
                        }
                    }
                }
                cond { i + 1 < n && text[i] == '\r' && text[i + 1] == '\n': { i += 1; } }
                cond {
                    i < n && text[i] != comma && text[i] != '\n': {
                        fail("text after a closing quote", line);
                    }
                }
            },
            else: {
                loop (nil; i < n && text[i] != comma && text[i] != '\n'; i += 1) {
                    cond { text[i] == '"': { fail("a quote inside a field", line); } }
                    field.push(text[i]);
                }
                cond {
                    i < n && text[i] == '\n' && #field > 0 && field[#field - 1] == '\r': {
                        field.pop();
                    }
                }
            }
        }
        row.push(string.from_bytes(field));
        cond {
            i >= n: { rows.push(row); more = false; },
            text[i] == comma: { i += 1; },
            else: {
                rows.push(row);
                row = [];
                i += 1;
                line += 1;
                more = i < n;
            }
        }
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
