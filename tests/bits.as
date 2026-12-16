# runs the bit operators over the ends of their range interpreted, without machine code and built
use fs
use env
use os

let assay = env.args()[0]
let folder = (env.get("TMPDIR") ?? "/tmp") + "/assay_bits"
let source = folder + "/cases.as"
let binary = folder + "/cases"

let words = [-2147483648, -2147483647, -1, 0, 1, 255, 2147483647, 2147483648, 4294967295]
let counts = [0, 1, 5, 31, 32]

fn cases() -> str {
    var text = "type wide = bits(34) signed\n"
    text += "type word = wide where it >= -2147483648 and it <= 4294967295\n"
    text += "type count = u8 where it <= 32\n"
    text += "fixed fn n(x: word) -> num \{ ~x }\n"
    for i, op in ["&", "|", "^", "<<", ">>"] {
        let kind = when { i < 3 -> "word", else -> "count" }
        text += "fixed fn f{i}(x: word, y: {kind}) -> num \{ x {op} y }\n"
        for x in words {
            for y in when { i < 3 -> words, else -> counts } { text += "print(f{i}({x}, {y}))\n" }
        }
    }
    for x in words { text += "print(n({x}))\n" }
    return text
}

fn report(result: map) -> str {
    let out = result["out"] ?? ""
    let err = (result["err"] ?? "").split("\n")[0]
    return "{result["status"]}\n{out}{err}"
}

fn three_ways(code: str) -> str {
    fs.write(source, code)
    let direct = report(os.run([assay, source]))
    let plain = report(os.run([assay, "--no-native", source]))
    let made = os.run([assay, "build", "-o", binary, source])
    when { made["status"] != 0 -> { error("build fails:\n{made["err"]}") } }
    let built = report(os.run([binary]))
    when {
        direct != plain -> { error("native and plain runs differ for\n{code}\n{direct}\n{plain}") }
        direct != built -> { error("built run differs for\n{code}\n{direct}\n{built}") }
    }
    return direct
}

fs.make_dir(folder)
let table = three_ways(cases()).split("\n")
assert(table[0] == "0", "Expected the cases to run")
assert(len(table) > 300, "Expected every case to print")

let range = "whole number from -2147483648 to 4294967295"
let count = "shift count that is a whole number from 0 to 32"
let faults = [
    ["&", "4294967296", "1", range],
    ["|", "-2147483649", "1", range],
    ["^", "0.5", "1", range],
    ["&", "1", "0.5", range],
    ["|", "1", "0 / 0", range],
    ["^", "1 / 0", "1", range],
    ["<<", "1", "33", count],
    [">>", "1", "-1", count],
    ["<<", "1", "0.5", count],
    [">>", "8", "1 / 0", count],
    ["<<", "4294967296", "1", range],
    ["~", "2.5", "0", range],
    ["~", "-2147483649", "0", range]
]
for fault in faults {
    let [op, x, y, want] = fault
    let body = when { op == "~" -> "print(~a)", else -> "print(a {op} b)" }
    let text = "var a = {x}\nvar b = {y}\n{body}\n"
    let first = three_ways(text).split("\n")[1]
    assert(first.has("error: {op} needs a {want}, not "), "Expected a fault for {text}got {first}")
}
fs.remove(source)
fs.remove(binary)
fs.remove(binary + ".mettle")
fs.remove(folder)
print("{len(table) - 2} bit cases and {len(faults)} faults ran the same three ways")
