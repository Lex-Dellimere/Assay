`the cli module reads command line arguments by a spec`

def cli = import "cli";

def spec = ["verbose": false, "count": 1, "name": "x", "tag": nil];
def read = fun (args) -> cli.parse(args, spec);

def none = read([]);
assert(none["verbose"] == false && none["count"] == 1 && none["name"] == "x", "Expected defaults");
assert(?none["tag"] && #none["rest"] == 0, "Expected a nil default and no rest");
assert(none.keys().join(",") == "verbose,count,name,tag,rest", "Expected the spec order and rest");
assert(#spec == 4 && !spec.has("rest"), "Expected the spec to stay as it was");

def flags = read(["--verbose", "--count", "3", "--name=bob", "--tag", "t"]);
assert(flags["verbose"] == true && flags["count"] == 3, "Expected a flag and a number");
assert(flags["name"] == "bob" && flags["tag"] == "t", "Expected strings");
assert(
    read(["--count=2.5"])["count"] == 2.5 && read(["--count", "-4"])["count"] == -4,
    "Expected numbers"
);
assert(read(["--count=0x10"])["count"] == 16, "Expected a hex number");
assert(read(["--count", "1", "--count", "2"])["count"] == 2, "Expected the last value to win");
assert(
    read(["--name="])["name"] == "" && read(["--name", ""])["name"] == "",
    "Expected empty text"
);
assert(read(["--name=a=b"])["name"] == "a=b", "Expected the first = to split");
assert(
    read(["--tag", "--verbose"])["tag"] == "--verbose",
    "Expected a value that looks like an option"
);
assert(read(["--name", "-"])["name"] == "-", "Expected a dash as a value");

def mixed = read(["a", "--verbose", "b", "-", "c"]);
assert(mixed["rest"].join(",") == "a,b,-,c" && mixed["verbose"], "Expected rest around options");
def ended = read(["--verbose", "--", "--count", "-x", "--"]);
assert(
    ended["rest"].join(",") == "--count,-x,--" && ended["count"] == 1,
    "Expected -- to end options"
);
assert(read(["", "-"])["rest"].join("|") == "|-", "Expected an empty argument in rest");
assert(
    cli.parse(["x"], [:])["rest"].join() == "x" && #cli.parse([], [:]) == 1,
    "Expected an empty spec"
);

def reason = fun (args) -> try read(args) catch (e) e.message;
def kind = fun (args) -> try read(args) catch (e) e.data;
assert(reason(["--nope"]) == "cli.parse: unknown option --nope", "Expected an unknown option");
assert(reason(["--nope=1"]) == "cli.parse: unknown option --nope", "Expected the name only");
assert(reason(["-v"]) == "cli.parse: unknown option -v", "Expected a short option to fail");
assert(reason(["--rest"]) == "cli.parse: unknown option --rest", "Expected rest to be no option");
assert(#read(["--"])["rest"] == 0, "Expected -- to be no option and no rest");
assert(reason(["--count"]) == "cli.parse: --count needs a value", "Expected a missing value");
assert(
    reason(["--verbose", "--name"]) == "cli.parse: --name needs a value",
    "Expected a late miss"
);
assert(
    reason(["--count", "ten"]) == "cli.parse: --count needs a number, not ten",
    "Expected a number"
);
assert(
    reason(["--count="]) == "cli.parse: --count needs a number, not ",
    "Expected an empty number"
);
assert(
    reason(["--verbose=true"]) == "cli.parse: --verbose takes no value",
    "Expected a flag to refuse"
);
assert(kind(["--nope"]) == "usage" && kind(["--count"]) == "usage", "Expected the kind usage");
assert(kind(["--count=x"]) == "usage" && kind(["--=1"]) == "usage", "Expected usage failures");
