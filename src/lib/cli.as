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

def read = fun (args: strings, spec: options): map -> {
    def out = spec.copy();
    def rest = [];
    var i = 0, ending = false;
    loop (nil; i < #args; i += 1) {
        def arg = args[i];
        cond {
            ending || #arg < 2 || arg[0] != '-': { rest.push(arg); },
            arg == "--": { ending = true; },
            else: {
                cond { !arg.starts("--"): { fail("unknown option " + arg); } }
                def body = arg.slice(2);
                def eq = body.find("=");
                def name = cond { ?eq: body, else: body.slice(0, eq) };
                cond { !spec.has(name): { fail("unknown option --" + name); } }
                def start = spec[name];
                var raw = cond { ?eq: nil, else: body.slice(eq + 1) };
                cond {
                    type(start) == "boolean": {
                        cond { !?raw: { fail("--" + name + " takes no value"); } }
                        out[name] = true;
                    },
                    else: {
                        cond {
                            ?raw && i + 1 >= #args: { fail("--" + name + " needs a value"); },
                            ?raw: { i += 1; raw = args[i]; }
                        }
                        def number = num(raw);
                        cond {
                            type(start) != "number": { out[name] = raw; },
                            ?number: { fail(fmt("--? needs a number, not ?", name, raw)); },
                            else: { out[name] = number; }
                        }
                    }
                }
            }
        }
    }
    out["rest"] = rest;
    ret out;
};

new nil { parse: read };
