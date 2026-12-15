# formats the files of the project and expects each one back as it is

let fs = import "fs", os = import "os"

let assay = os.args()[0]
let folder = (os.env("TMPDIR") ?? "/tmp") + "/assay_format"

# what assay prints for the arguments, which must end with status 0
fn output(arguments: array) -> str {
    let result = os.run([assay].concat(arguments))
    when {
        result["status"] != 0 -> { error("assay {arguments} fails:\n{result["err"]}") }
    }
    return result["out"]
}

var kept = 0
for source in ["examples", "tests/programs", "bench", "src/lib"] {
    for name in fs.list(source) {
        let file = source + "/" + name
        when { not name.ends(".as") -> { continue } }
        when {
            output(["-f", file]) != fs.read(file) -> {
                error("{file} is not formatted, assay -f -w {file} fixes it")
            }
        }
        kept += 1
    }
}

fs.make_dir(folder)
let copy = folder + "/messy.as"
let once = output(["-f", "tests/format/messy.as"])
fs.write(copy, once)
assert(output(["-f", copy]) == once, "Expected formatted text to stay as it is")

fs.write(copy, fs.read("tests/format/messy.as"))
assert(output(["-f", "-w", copy]) == copy + "\n", "Expected -w to name the file it changed")
assert(fs.read(copy) == once, "Expected -w to write the formatted text")
assert(output(["-f", "-w", copy, copy]) == "", "Expected -w to name no file that it keeps")

fs.write(copy, "let broken = (1\n")
let refused = os.run([assay, "-f", "-w", copy])
assert(refused["status"] == 1 and refused["out"] == "", "Expected a syntax error to be reported")
assert(fs.read(copy) == "let broken = (1\n", "Expected a file with a syntax error to stay")
fs.remove(copy)
fs.remove(folder)
print("{kept} files keep their format")
