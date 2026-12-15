`formats the files of the project and expects each one back as it is`

def fs = import "fs", os = import "os";

def assay = os.args()[0];
def folder = (os.env("TMPDIR") ?? "/tmp") + "/assay_format";

`what assay prints for the arguments, which must end with status 0`
def output = fun (arguments) -> {
    def result = os.run([assay].concat(arguments));
    cond {
        result["status"] != 0: { error(fmt("assay ? fails:\n?", arguments, result["err"])); }
    }
    ret result["out"];
};

var kept = 0;
for (source in ["examples", "tests/programs", "bench", "src/lib"]) {
    for (name in fs.list(source)) {
        def file = source + "/" + name;
        cond { !name.ends(".as"): { continue; } }
        cond {
            output(["-f", file]) != fs.read(file): {
                error(fmt("? is not formatted, assay -f -w ? fixes it", file, file));
            }
        }
        kept += 1;
    }
}

fs.make_dir(folder);
def copy = folder + "/messy.as";
def once = output(["-f", "tests/format/messy.as"]);
fs.write(copy, once);
assert(output(["-f", copy]) == once, "Expected formatted text to stay as it is");

fs.write(copy, fs.read("tests/format/messy.as"));
assert(output(["-f", "-w", copy]) == copy + "\n", "Expected -w to name the file it changed");
assert(fs.read(copy) == once, "Expected -w to write the formatted text");
assert(output(["-f", "-w", copy, copy]) == "", "Expected -w to name no file that it keeps");

fs.write(copy, "def broken = (1;\n");
def refused = os.run([assay, "-f", "-w", copy]);
assert(refused["status"] == 1 && refused["out"] == "", "Expected a syntax error to be reported");
assert(fs.read(copy) == "def broken = (1;\n", "Expected a file with a syntax error to stay");
fs.remove(copy);
fs.remove(folder);
printf("? files keep their format\n", kept);
