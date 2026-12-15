# runs every assay example in the documents and expects each to end with status 0

let fs = import "fs", os = import "os"

let assay = os.args()[0]
let folder = (os.env("TMPDIR") ?? "/tmp") + "/assay_docs"

# the code of each block that starts with an assay fence
fn examples(page: str) -> array {
    let found = []
    let parts = page.split("```assay\n")
    for i in 1..len(parts) {
        found.push(parts[i].split("\n```")[0] + "\n")
    }
    return found
}

check len(examples("text")) == 0
check examples("a\n```assay\nlet x = 1\n```\nb")[0] == "let x = 1\n"

let pages = ["README.md", "docs/reference.md", "docs/guide.md"]
for name in fs.list("docs/lib") { pages.push("docs/lib/" + name) }

fs.make_dir(folder)
var ran = 0
for page in pages {
    for i, code in examples(fs.read(page)) {
        let file = folder + "/example.as"
        fs.write(file, code)
        let result = os.run([assay, file], "one\ntwo\n")
        when {
            result["status"] != 0 -> {
                error("example {i + 1} of {page} fails:\n{result["out"]}{result["err"]}")
            }
        }
        ran += 1
    }
}
fs.remove(folder + "/example.as")
fs.remove(folder)
print("{ran} examples ran")
