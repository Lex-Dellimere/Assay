# reads and writes comma separated values

let string = import "string"

type separator = str where len(it) == 1 and it != "\"" and it != "\n" and it != "\r"

type table = array where is_table(it)

fn is_table(rows: array) -> bool {
    rows.all(fn (row) {
        return type(row) == "array" and row.all(fn (field) { type(field) == "string" })
    })
}

fn fail(why: str, line: int) -> nil { error("csv.parse: {why} at line {line}", "syntax") }

# a field in quotes from text[at]: its text, the index after it and the line breaks inside it
fn quoted(text: str, at: int, comma: int, line: int) -> array {
    let bytes = []
    var i = at + 1, crossed = 0, open = true
    for open {
        when { i >= len(text) -> { fail("a quote is never closed", line) } }
        let doubled = text[i] == '"' and i + 1 < len(text) and text[i + 1] == '"'
        when {
            text[i] == '"' and not doubled -> { open = false }
            else -> {
                when { text[i] == '\n' -> { crossed += 1 } }
                bytes.push(text[i])
            }
        }
        i += when { doubled -> 2, else -> 1 }
    }
    when { i + 1 < len(text) and text[i] == '\r' and text[i + 1] == '\n' -> { i += 1 } }
    let stray = i < len(text) and text[i] != comma and text[i] != '\n'
    when { stray -> { fail("text after a closing quote", line + crossed) } }
    return [string.from_bytes(bytes), i, crossed]
}

# a field without quotes from text[at], in the same form
fn plain(text: str, at: int, comma: int, line: int) -> array {
    var i = at
    for i < len(text) and text[i] != comma and text[i] != '\n' {
        when { text[i] == '"' -> { fail("a quote inside a field", line) } }
        i += 1
    }
    let cut = i < len(text) and text[i] == '\n' and i > at and text[i - 1] == '\r'
    return [text.slice(at, when { cut -> i - 1, else -> i }), i, 0]
}

fn read(text: str, sep: separator = ",") -> array {
    let rows = []
    var row = [], at = 0, line = 1, owed = len(text) > 0
    for owed {
        let [field, next, crossed] = when {
            at < len(text) and text[at] == '"' -> quoted(text, at, sep[0], line)
            else -> plain(text, at, sep[0], line)
        }
        let ended = next >= len(text) or text[next] == '\n'
        row.push(field)
        when { ended -> { rows.push(row); row = [] } }
        line += crossed + when { ended -> 1, else -> 0 }
        at = next + 1
        owed = not ended or at < len(text)
    }
    return rows
}

fn needs_quotes(field: str, sep: separator) -> bool {
    for b in field {
        when { b == sep[0] or b == '"' or b == '\n' or b == '\r' -> { return true } }
    }
    return false
}

fn write(rows: table, sep: separator = ",") -> str {
    let lines = []
    for row in rows {
        let fields = row.map(fn (field) {
            when {
                needs_quotes(field, sep) -> "\"" + field.replace("\"", "\"\"") + "\""
                else -> field
            }
        })
        lines.push(fields.join(sep) + "\n")
    }
    return lines.join()
}

new nil { parse: read, text: write }
