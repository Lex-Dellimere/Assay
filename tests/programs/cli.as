# the cli module reads command line arguments by a spec
use cli

let spec = ["verbose": false, "count": 1, "name": "x", "tag": nil]
fn read(args: [str]) -> map { cli.parse(args, spec) }

let none = read([])
assert(
    none["verbose"] == false and none["count"] == 1 and none["name"] == "x",
    "Expected defaults"
)
assert(none["tag"] == nil and len(none["rest"]) == 0, "Expected a nil default and no rest")
assert(none.keys().join(",") == "verbose,count,name,tag,rest", "Expected the spec order and rest")
assert(len(spec) == 4 and not spec.has("rest"), "Expected the spec to stay as it was")

let flags = read(["--verbose", "--count", "3", "--name=bob", "--tag", "t"])
assert(flags["verbose"] == true and flags["count"] == 3, "Expected a flag and a number")
assert(flags["name"] == "bob" and flags["tag"] == "t", "Expected strings")
assert(
    read(["--count=2.5"])["count"] == 2.5 and read(["--count", "-4"])["count"] == -4,
    "Expected numbers"
)
assert(read(["--count=0x10"])["count"] == 16, "Expected a hex number")
assert(read(["--count", "1", "--count", "2"])["count"] == 2, "Expected the last value to win")
assert(
    read(["--name="])["name"] == "" and read(["--name", ""])["name"] == "",
    "Expected empty text"
)
assert(read(["--name=a=b"])["name"] == "a=b", "Expected the first = to split")
assert(
    read(["--tag=--verbose"])["tag"] == "--verbose",
    "Expected a value that looks like an option after ="
)
assert(read(["--name", "-"])["name"] == "-", "Expected a dash as a value")

let mixed = read(["a", "--verbose", "b", "-", "c"])
assert(mixed["rest"].join(",") == "a,b,-,c" and mixed["verbose"], "Expected rest around options")
let ended = read(["--verbose", "--", "--count", "-x", "--"])
assert(
    ended["rest"].join(",") == "--count,-x,--" and ended["count"] == 1,
    "Expected -- to end options"
)
assert(read(["", "-"])["rest"].join("|") == "|-", "Expected an empty argument in rest")
assert(
    cli.parse(["x"], [:])["rest"].join() == "x" and len(cli.parse([], [:])) == 1,
    "Expected an empty spec"
)

fn reason(args: [str]) -> any { try read(args) catch e { e.message } }
fn kind(args: [str]) -> any { try read(args) catch e { e.data } }
assert(
    reason(["--nope"]) == "cli.parse: unknown option '--nope' (did you mean '--name'?)",
    "Expected an unknown option with a suggestion"
)
assert(reason(["--zzz=1"]) == "cli.parse: unknown option '--zzz=1'", "Expected the whole word")
assert(reason(["-v"]) == "cli.parse: unknown option '-v'", "Expected a short option to fail")
assert(reason(["--help"]) == "cli.parse: unknown option '--help'", "Expected help to be no option")
assert(reason(["--rest"]) == "cli.parse: unknown option '--rest'", "Expected rest to be no option")
assert(len(read(["--"])["rest"]) == 0, "Expected -- to be no option and no rest")
assert(read(["-5", "-"])["rest"].join(",") == "-5,-", "Expected a negative number in rest")
assert(
    reason(["--count"]) == "cli.parse: option '--count' needs a value",
    "Expected a missing value"
)
assert(
    reason(["--verbose", "--name"]) == "cli.parse: option '--name' needs a value",
    "Expected a late miss"
)
assert(
    reason(["--tag", "--verbose"]) == "cli.parse: option '--tag' needs a value",
    "Expected a word that looks like an option to be no value"
)
assert(
    reason(["--count", "ten"]) == "cli.parse: invalid value 'ten' for '--count'",
    "Expected a number"
)
assert(
    reason(["--count="]) == "cli.parse: invalid value '' for '--count'",
    "Expected an empty number"
)
assert(
    reason(["--verbose=maybe"]) ==
        "cli.parse: invalid value 'maybe' for '--verbose': expected true or false",
    "Expected a flag to refuse"
)
assert(kind(["--nope"]) == "usage" and kind(["--count"]) == "usage", "Expected the kind usage")
assert(kind(["--count=x"]) == "usage" and kind(["--=1"]) == "usage", "Expected usage failures")

assert(read(["--verbose=true"])["verbose"], "Expected true after = on a flag")
assert(not read(["--verbose=no"])["verbose"], "Expected false after = on a flag")
assert(not cli.parse(["--on=0"], ["on": true])["on"], "Expected a flag to turn off")
assert(cli.parse([], ["on": true])["on"], "Expected a default of true to stay")
assert(cli.parse(["--n=1e3"], ["n": 0])["n"] == 1000, "Expected an exponent")

let help = cli.help(spec)
assert(help.starts("Usage: program [OPTIONS] [ARGS...]\n"), "Expected a usage line")
assert(help.has("--count <NUMBER>  a number [default: 1]"), "Expected a number option")
assert(help.has("--name <VALUE>    text [default: x]"), "Expected a string option")
assert(help.has("--verbose         set when given"), "Expected a flag")
assert(help.has("--tag <VALUE>     text, nil when absent"), "Expected a nil default")
assert(not help.has("--help"), "Expected no help option")
assert(cli.help(spec, "tool").starts("Usage: tool [OPTIONS]"), "Expected the program name")
assert(cli.help([:]).starts("Usage: program [ARGS...]\n"), "Expected no options")
