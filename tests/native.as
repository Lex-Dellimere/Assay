# runs each file in tests/native as machine code and interpreted, and expects the same result

let fs = import "fs", os = import "os"

let assay = os.args()[0]
var ran = 0
for name in fs.list("tests/native") {
    let file = "tests/native/" + name
    let fast = os.run([assay, "-u", file])
    let slow = os.run([assay, "-u", "--no-native", file])
    when { str(fast) != str(slow) -> { error("{file} differs:\n{fast}\n{slow}") } }
    ran += 1
}
print("{ran} files ran the same both ways")
