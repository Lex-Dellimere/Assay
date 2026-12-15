`the path module cuts, joins and cleans paths`

def path = import "path";

assert(path.join("a", "b") == "a/b", "Expected two names to join");
assert(path.join("a", "b", "c.txt") == "a/b/c.txt", "Expected three names to join");
assert(path.join("a/", "/b") == "a/b", "Expected one slash between names");
assert(path.join("/a/b", "../c") == "/a/c", "Expected a join to clean");
assert(path.join("a", "") == "a" && path.join("", "a") == "a", "Expected an empty name to drop");
assert(path.join("") == "" && path.join() == "", "Expected nothing to join to nothing");
assert(path.join("a") == "a" && path.join("a//b") == "a/b", "Expected one name to clean");

assert(path.dir("a/b/c.txt") == "a/b", "Expected the directory");
assert(path.dir("c.txt") == "." && path.dir("/c") == "/", "Expected . and / as directories");
assert(path.dir("a/b/") == "a/b" && path.dir("") == ".", "Expected the rule of a final slash");
assert(path.name("a/b/c.txt") == "c.txt" && path.name("a/b/") == "b", "Expected the last name");
assert(path.name("/") == "" && path.name("") == "" && path.name("//") == "", "Expected no name");
assert(path.stem("a/b/c.txt") == "c" && path.stem("a/b.tar.gz") == "b.tar", "Expected a stem");
assert(path.stem(".bashrc") == ".bashrc" && path.stem("a/") == "a", "Expected a dot name to stay");
assert(path.ext("a/b.tar.gz") == ".gz" && path.ext("c.txt") == ".txt", "Expected an extension");
assert(path.ext("a.d/b") == "" && path.ext(".bashrc") == "" && path.ext("") == "", "Expected none");

assert(path.parts("a/b/c").join("|") == "a|b|c", "Expected the names of a path");
assert(path.parts("/a//b/").join("|") == "/|a|b", "Expected a root and no empty names");
assert(#path.parts("") == 0 && path.parts("/").join("|") == "/", "Expected few parts");
assert(path.parts("a/./..").join("|") == "a|.|..", "Expected dots to stay");

assert(path.clean("a/./b//c/") == "a/b/c", "Expected dots and slashes to go");
assert(path.clean("a/b/../c") == "a/c" && path.clean("a/b/../../..") == "..", "Expected ..");
assert(path.clean("/../a") == "/a" && path.clean("../a") == "../a", "Expected .. at the top");
assert(path.clean("") == "." && path.clean("./") == "." && path.clean("/") == "/", "Expected .");

assert(path.is_abs("/a") && path.is_abs("/"), "Expected an absolute path");
assert(!path.is_abs("a/b") && !path.is_abs("") && !path.is_abs("./a"), "Expected a relative path");

check fun (p: str) -> path.clean(path.clean(p)) == path.clean(p);
