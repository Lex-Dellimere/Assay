# runs every assay example in the documents and expects each to end with status 0
use fs
use env
use os

let assay = env.args()[0]
let folder = (env.get("TMPDIR") ?? "/tmp") + "/assay_docs"

# the code of each block that starts with an assay fence, and the text of an output block right
# after it or nil
fn examples(text: str) -> array {
    let found = []
    let page = text.replace("\r\n", "\n")
    let parts = page.split("```assay\n")
    for i in 1..len(parts) {
        let pieces = parts[i].split("\n```")
        let follows = len(pieces) > 2 and pieces[1] == "\n" and pieces[2].starts("output\n")
        let shown = when { follows -> pieces[2].slice(7) + "\n", else -> nil }
        found.push([pieces[0] + "\n", shown])
    }
    return found
}

check len(examples("text")) == 0
check len(examples("```assay\r\nlet x = 1\r\n```\r\n")) == 1
check examples("```assay\r\nprint(1)\r\n```\r\n\r\n```output\r\n1\r\n```\r\n")[0][1] == "1\n"
check examples("a\n```assay\nlet x = 1\n```\nb")[0] == ["let x = 1\n", nil]
check examples("```assay\nprint(1)\n```\n\n```output\n1\n```\n")[0][1] == "1\n"

let pages = [
    "README.md", "docs/overview.md", "docs/reference.md", "docs/guide.md", "docs/embedding.md"
]
for name in fs.list("docs/lib") { pages.push("docs/lib/" + name) }

fs.make_dir(folder)
var ran = 0
for page in pages {
    for i, found in examples(fs.read(page)) {
        let [code, shown] = found
        let file = folder + "/example.as"
        fs.write(file, code)
        let result = os.run([assay, file], "one\ntwo\n")
        when {
            result["status"] != 0 -> {
                error("example {i + 1} of {page} fails:\n{result["out"]}{result["err"]}")
            }
            shown != nil and result["out"] != shown -> {
                error("example {i + 1} of {page} prints\n{result["out"]}and not\n{shown}")
            }
        }
        ran += 1
    }
}
when { ran == 0 -> { error("no example in the documents ran") } }
fs.remove(folder + "/example.as")
fs.remove(folder)
print("{ran} examples ran")
