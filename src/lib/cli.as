# reads command line arguments by a spec of option names and defaults

fn strings(args: array) { args.all(fn (arg) { type(arg) == "string" }) }

fn options(spec: map) {
    fn named(k) {
        return type(k) == "string" and len(k) > 0 and not k.has("=") and not k.starts("-") and
            k != "rest"
    }
    let kinds = ["nil", "boolean", "number", "string"]
    return spec.keys().all(named) and spec.values().all(fn (v) { kinds.has(type(v)) })
}

fn fail(why: str) { error("cli.parse: " + why, "usage") }

fn is_option(arg: str) -> bool { len(arg) >= 2 and arg[0] == '-' }

# the name of an option and the value after its "=", or nil
fn split(arg: str, spec: map) -> array {
    when { not arg.starts("--") -> { fail("unknown option " + arg) } }
    let body = arg.slice(2), eq = body.find("=")
    let name = when { eq == nil -> body, else -> body.slice(0, eq) }
    when { not spec.has(name) -> { fail("unknown option --" + name) } }
    return [name, when { eq == nil -> nil, else -> body.slice(eq + 1) }]
}

fn flag(name: str, given) {
    when {
        given == nil -> true
        else -> fail("--" + name + " takes no value")
    }
}

# the text of a value as the kind of its default asks
fn typed(name: str, start, raw: str) {
    let number = num(raw)
    return when {
        type(start) != "number" -> raw
        number == nil -> fail("--{name} needs a number, not {raw}")
        else -> number
    }
}

fn read(args: strings, spec: options) -> map {
    let out = spec.copy(), rest = []
    var at = 0
    for at < len(args) and args[at] != "--" {
        when { not is_option(args[at]) -> { rest.push(args[at]); { at += 1; continue } } }
        let [name, given] = split(args[at], spec)
        when {
            type(spec[name]) == "boolean" -> { out[name] = flag(name, given) }
            given != nil -> { out[name] = typed(name, spec[name], given) }
            at + 1 >= len(args) -> { fail("--" + name + " needs a value") }
            else -> {
                at += 1
                out[name] = typed(name, spec[name], args[at])
            }
        }
        at += 1
    }
    out["rest"] = rest.concat(args.slice(at + 1))
    return out
}

new nil { parse: read }
