# the cli module reads command line arguments by a spec

let cli = import "cli"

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
    read(["--tag", "--verbose"])["tag"] == "--verbose",
    "Expected a value that looks like an option"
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
assert(reason(["--nope"]) == "cli.parse: unknown option --nope", "Expected an unknown option")
assert(reason(["--nope=1"]) == "cli.parse: unknown option --nope", "Expected the name only")
assert(reason(["-v"]) == "cli.parse: unknown option -v", "Expected a short option to fail")
assert(reason(["--rest"]) == "cli.parse: unknown option --rest", "Expected rest to be no option")
assert(len(read(["--"])["rest"]) == 0, "Expected -- to be no option and no rest")
assert(reason(["--count"]) == "cli.parse: --count needs a value", "Expected a missing value")
assert(
    reason(["--verbose", "--name"]) == "cli.parse: --name needs a value",
    "Expected a late miss"
)
assert(
    reason(["--count", "ten"]) == "cli.parse: --count needs a number, not ten",
    "Expected a number"
)
assert(
    reason(["--count="]) == "cli.parse: --count needs a number, not ",
    "Expected an empty number"
)
assert(
    reason(["--verbose=true"]) == "cli.parse: --verbose takes no value",
    "Expected a flag to refuse"
)
assert(kind(["--nope"]) == "usage" and kind(["--count"]) == "usage", "Expected the kind usage")
assert(kind(["--count=x"]) == "usage" and kind(["--=1"]) == "usage", "Expected usage failures")
