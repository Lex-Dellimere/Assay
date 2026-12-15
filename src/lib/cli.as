`reads command line arguments by a spec of option names and defaults`

def strings = fun (args: array) -> args.all(fun (arg) -> type(arg) == "string");

def options = fun (spec: map) -> {
    def named = fun (k) -> {
        ret type(k) == "string" && #k > 0 && !k.has("=") && !k.starts("-") && k != "rest";
    };
    def kinds = ["nil", "boolean", "number", "string"];
    ret spec.keys().all(named) && spec.values().all(fun (v) -> kinds.has(type(v)));
};

def fail = fun (why: str) -> error("cli.parse: " + why, "usage");

def is_option = fun (arg: str): bool -> #arg >= 2 && arg[0] == '-';

`the name of an option and the value after its "=", or nil`
def split = fun (arg: str, spec: map): array -> {
    cond { !arg.starts("--"): { fail("unknown option " + arg); } }
    def body = arg.slice(2), eq = body.find("=");
    def name = cond { ?eq: body, else: body.slice(0, eq) };
    cond { !spec.has(name): { fail("unknown option --" + name); } }
    ret [name, cond { ?eq: nil, else: body.slice(eq + 1) }];
};

def flag = fun (name: str, given) -> cond {
    ?given: true,
    else: fail("--" + name + " takes no value")
};

`the text of a value as the kind of its default asks`
def typed = fun (name: str, start, raw: str) -> {
    def number = num(raw);
    ret cond {
        type(start) != "number": raw,
        ?number: fail(fmt("--? needs a number, not ?", name, raw)),
        else: number
    };
};

def read = fun (args: strings, spec: options): map -> {
    def out = spec.copy(), rest = [];
    var at = 0;
    loop (nil; at < #args && args[at] != "--"; at += 1) {
        cond { !is_option(args[at]): { rest.push(args[at]); continue; } }
        def [name, given] = split(args[at], spec);
        cond {
            type(spec[name]) == "boolean": { out[name] = flag(name, given); },
            !?given: { out[name] = typed(name, spec[name], given); },
            at + 1 >= #args: { fail("--" + name + " needs a value"); },
            else: {
                at += 1;
                out[name] = typed(name, spec[name], args[at]);
            }
        }
    }
    out["rest"] = rest.concat(args.slice(at + 1));
    ret out;
};

new nil { parse: read };
