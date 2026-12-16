# reads json text into values and writes values as json text

pub fn parse(source: str) -> any {
    var pos = 0, depth = 0
    let n = len(source)
    fn fail(why) { error("json.parse: {why} at byte {pos}", "syntax") }
    fn skip() { pos = _skip(source, pos) }
    fn hex4() {
        let code = num("0x" + source.slice(pos, pos + 4))
        when { code == nil or pos + 4 > n -> { fail("a \\u escape needs four hex digits") } }
        pos += 4
        return code
    }
    fn escape() {
        let b = source[pos + 1]
        pos += 2
        when { b != 'u' -> { return _unescape(b) ?? fail("unknown escape") } }
        var code = hex4()
        when { code >= 0xDC00 and code < 0xE000 -> { fail("a low surrogate stands alone") } }
        when {
            code >= 0xD800 and code < 0xDC00 -> {
                when { source.slice(pos, pos + 2) != "\\u" -> { fail("a high surrogate stands alone") } }
                pos += 2
                let low = hex4()
                when { low < 0xDC00 or low >= 0xE000 -> { fail("a high surrogate stands alone") } }
                code = 0x10000 + (code - 0xD800) * 1024 + (low - 0xDC00)
            }
        }
        return _utf8(code)
    }
    fn text_value() {
        pos += 1
        var start = pos, parts = nil
        for {
            pos = _scan(source, pos)
            when { pos >= n -> { fail("a string does not end") } }
            when { source[pos] == '"' -> { break } }
            when { source[pos] < 32 -> { fail("a control character stands in a string") } }
            parts = parts ?? []
            parts.push(source.slice(start, pos))
            when { pos + 1 >= n -> { fail("a string does not end") } }
            parts.push(escape())
            start = pos
        }
        pos += 1
        when { parts == nil -> { return source.slice(start, pos - 1) } }
        return parts.push(source.slice(start, pos - 1)).join()
    }
    fn number() {
        let start = pos
        pos = _number_end(source, pos)
        let digits = source.slice(start, pos)
        let lead = when { digits.slice(0, 1) == "-" -> 1, else -> 0 }
        let zero = digits.slice(lead, lead + 1) == "0" and len(digits) > lead + 1
        when { zero and source[start + lead + 1] >= '0' and source[start + lead + 1] <= '9' -> {
            fail("a number starts with 0")
        } }
        let got = num(digits) ?? fail("bad number")
        when { got - got != 0 -> { fail("a number too large") } }
        return got
    }
    fn word(name, gives) {
        when { source.slice(pos, pos + len(name)) != name -> { fail("unknown word") } }
        pos += len(name)
        return gives
    }
    var value = nil
    fn nest() {
        depth += 1
        when { depth > 200 -> { fail("nested too deeply") } }
        let inner = value()
        depth -= 1
        return inner
    }
    fn items() {
        let out = []
        pos += 1
        skip()
        when { pos < n and source[pos] == ']' -> { pos += 1; return out } }
        for {
            out.push(nest())
            skip()
            when { pos >= n -> { fail("an array does not end") } }
            let b = source[pos]
            pos += 1
            when {
                b == ']' -> { return out }
                b != ',' -> { fail("expected ',' or ']'") }
            }
        }
    }
    fn entries() {
        let out = [:]
        pos += 1
        skip()
        when { pos < n and source[pos] == '}' -> { pos += 1; return out } }
        for {
            skip()
            when { pos >= n or source[pos] != '"' -> { fail("expected a key in quotes") } }
            let key = text_value()
            skip()
            when { pos >= n or source[pos] != ':' -> { fail("expected ':' after a key") } }
            pos += 1
            out[key] = nest()
            skip()
            when { pos >= n -> { fail("an object does not end") } }
            let b = source[pos]
            pos += 1
            when {
                b == '}' -> { return out }
                b != ',' -> { fail("expected ',' or '}'") }
            }
        }
    }
    value = fn () {
        skip()
        when { pos >= n -> { fail("the text ends early") } }
        let b = source[pos]
        return when {
            b == '{' -> entries()
            b == '[' -> items()
            b == '"' -> text_value()
            b == 't' -> word("true", true)
            b == 'f' -> word("false", false)
            b == 'n' -> word("null", nil)
            b == '-' or b >= '0' and b <= '9' -> number()
            else -> fail("unexpected byte")
        }
    }
    let result = value()
    skip()
    when { pos < n -> { fail("text after the value") } }
    return result
}

fn refuse(why: str) -> nil { error("json.text: " + why, "bad_value") }

fn write(v: any, out: array, indent: int, depth: int) -> nil {
    when { depth > 200 -> { refuse("a value nested more than 200 levels or that holds itself") } }
    let kind = type(v)
    let gap = when { indent > 0 -> "\n" + " ".repeat(indent * depth), else -> "" }
    let inner = when { indent > 0 -> gap + " ".repeat(indent), else -> "" }
    var first = true
    when {
        kind == "nil" -> { out.push("null") }
        kind == "boolean" -> { out.push(str(v)) }
        kind == "string" -> { out.push(_quote(v)) }
        kind == "number" -> {
            when { v != v or v - v != 0 -> { refuse("cannot write " + str(v)) } }
            out.push(str(v))
        }
        kind == "array" -> {
            out.push("[")
            for item in v {
                out.push(when { first -> inner, else -> "," + inner })
                first = false
                write(item, out, indent, depth + 1)
            }
            out.push(when { first -> "]", else -> gap + "]" })
        }
        kind == "map" -> {
            out.push("\{")
            for key, item in v {
                when { type(key) != "string" -> { refuse("a key must be a string") } }
                out.push(when { first -> inner, else -> "," + inner })
                first = false
                out.push(_quote(key))
                out.push(when { indent > 0 -> ": ", else -> ":" })
                write(item, out, indent, depth + 1)
            }
            out.push(when { first -> "}", else -> gap + "}" })
        }
        else -> { refuse("cannot write " + kind) }
    }
    nil
}

pub fn text(v: any, indent: int = 0) -> str {
    let out = []
    write(v, out, indent, 0)
    return out.join()
}
