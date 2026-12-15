# the path module cuts, joins and cleans paths

let path = import "path"

assert(path.join("a", "b") == "a/b", "Expected two names to join")
assert(path.join("a", "b", "c.txt") == "a/b/c.txt", "Expected three names to join")
assert(path.join("a/", "/b") == "a/b", "Expected one slash between names")
assert(path.join("/a/b", "../c") == "/a/c", "Expected a join to clean")
assert(path.join("a", "") == "a" and path.join("", "a") == "a", "Expected an empty name to drop")
assert(path.join("") == "" and path.join() == "", "Expected nothing to join to nothing")
assert(path.join("a") == "a" and path.join("a//b") == "a/b", "Expected one name to clean")

assert(path.dir("a/b/c.txt") == "a/b", "Expected the directory")
assert(path.dir("c.txt") == "." and path.dir("/c") == "/", "Expected . and / as directories")
assert(path.dir("a/b/") == "a/b" and path.dir("") == ".", "Expected the rule of a final slash")
assert(path.name("a/b/c.txt") == "c.txt" and path.name("a/b/") == "b", "Expected the last name")
assert(path.name("/") == "" and path.name("") == "" and path.name("//") == "", "Expected no name")
assert(path.stem("a/b/c.txt") == "c" and path.stem("a/b.tar.gz") == "b.tar", "Expected a stem")
assert(
    path.stem(".bashrc") == ".bashrc" and path.stem("a/") == "a",
    "Expected a dot name to stay"
)
assert(path.ext("a/b.tar.gz") == ".gz" and path.ext("c.txt") == ".txt", "Expected an extension")
assert(
    path.ext("a.d/b") == "" and path.ext(".bashrc") == "" and path.ext("") == "",
    "Expected none"
)

assert(path.parts("a/b/c").join("|") == "a|b|c", "Expected the names of a path")
assert(path.parts("/a//b/").join("|") == "/|a|b", "Expected a root and no empty names")
assert(len(path.parts("")) == 0 and path.parts("/").join("|") == "/", "Expected few parts")
assert(path.parts("a/./..").join("|") == "a|.|..", "Expected dots to stay")

assert(path.clean("a/./b//c/") == "a/b/c", "Expected dots and slashes to go")
assert(path.clean("a/b/../c") == "a/c" and path.clean("a/b/../../..") == "..", "Expected ..")
assert(path.clean("/../a") == "/a" and path.clean("../a") == "../a", "Expected .. at the top")
assert(path.clean("") == "." and path.clean("./") == "." and path.clean("/") == "/", "Expected .")

assert(path.is_abs("/a") and path.is_abs("/"), "Expected an absolute path")
assert(
    not path.is_abs("a/b") and not path.is_abs("") and not path.is_abs("./a"),
    "Expected a relative path"
)

check all p: str -> path.clean(path.clean(p)) == path.clean(p)
