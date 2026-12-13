`runs every assay example in the documents and expects each to end with status 0`

def fs = import "fs", os = import "os";

def assay = os.args()[0];
def folder = (os.env("TMPDIR") ?? "/tmp") + "/assay_docs";

`the code of each block that starts with an assay fence`
def examples = fun (page: str): array -> {
    def found = [];
    def parts = page.split("```assay\n");
    for (i in 1..#parts) {
        found.push(parts[i].split("\n```")[0] + "\n");
    }
    ret found;
};

check #examples("text") == 0;
check examples("a\n```assay\ndef x = 1;\n```\nb")[0] == "def x = 1;\n";

def pages = ["README.md", "docs/reference.md"];
for (name in fs.list("docs/lib")) { pages.push("docs/lib/" + name); }

fs.make_dir(folder);
var ran = 0;
for (page in pages) {
    for (i, code in examples(fs.read(page))) {
        def file = folder + "/example.as";
        fs.write(file, code);
        def result = os.run([assay, file], "one\ntwo\n");
        cond {
            result["status"] != 0: {
                error(fmt("example ? of ? fails:\n??", i + 1, page, result["out"], result["err"]));
            }
        }
        ran += 1;
    }
}
fs.remove(folder + "/example.as");
fs.remove(folder);
printf("? examples ran\n", ran);
