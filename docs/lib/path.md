# path

`use path`

A path is a string. The separator is `/`, and a backslash is an ordinary byte. No function reads
the file system.

- `path.join(a, b, ...)` joins its arguments with one `/` between them and cleans the result. An
  empty argument drops out, and `path.join()` is `""`.
- `path.clean(p)` removes each `.` name, resolves each `..` against the name before it, joins
  repeated slashes and drops a final slash. A `..` above the root of an absolute path is
  dropped, and one above a relative path stays. An empty path becomes `"."`.
- `path.is_abs(p)` is `true` when the path starts with `/`.
- `path.base(p)` returns the last name, without trailing slashes. `""` gives `"."` and a path of
  only slashes gives `"/"`.
- `path.dir(p)` returns everything before the last name, `"."` when there is none and `"/"` for
  a name in the root. It leaves the rest of the path as it is, and a final slash counts as an
  empty last name, so `"a/b/"` gives `"a/b"`.
- `path.ext(p)` returns the extension of the last name with its dot, or `""` when it has none. A
  dot at the start of a name does not start an extension.
- `path.stem(p)` returns the last name without its extension.
- `path.parts(p)` returns the names of the path as an array, led by `"/"` when the path is
  absolute. Empty names are left out. Mettle has no counterpart, so this function has its own
  code.

Each of these works on text alone, so a `static` or a `lazy` may call them. The module binds
[std path](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/path.mettle).

## Joining and cleaning

```assay
use path

print(path.join("/srv", "site/", "../logs", "app.tar.gz"))
print(path.join("a", "", "b"))
print(path.join("a", "/b"))
print(path.join("a/b", "../../.."))
print(path.join() == "")
print(path.clean("a/./b//../c/"))
print(path.clean("/../a"))
print(path.clean("../a"))
print(path.clean(""))
print(path.is_abs("/a"), path.is_abs("a/b"), path.is_abs(""))
```

```output
/srv/logs/app.tar.gz
a/b
a/b
..
true
a/c
/a
../a
.
true false false
```

- The first `path.join` makes line 1. `site/` and `..` cancel, so `site` leaves the path and the
  result is `/srv/logs/app.tar.gz`.
- `path.join("a", "", "b")` makes line 2. The empty argument drops out.
- `path.join("a", "/b")` makes line 3. A second argument that starts with `/` does not reset the
  path, so the result is `a/b`.
- `path.join("a/b", "../../..")` makes line 4. Two of the dots remove `b` and `a`, and the
  third stays at the top of a relative path, so the result is `..`.
- `path.join() == ""` makes line 5, `true`.
- `path.clean("a/./b//../c/")` makes line 6. The `.` goes, the double slash becomes one, `..`
  removes `b` and the final slash drops.
- `path.clean("/../a")` makes line 7. A `..` above the root is dropped.
- `path.clean("../a")` makes line 8. A `..` above a relative path stays.
- `path.clean("")` makes line 9, `"."`.
- The last `print` makes line 10, the three answers of `path.is_abs`.

## Cutting a path

```assay
use path

let file = "/srv/logs/app.tar.gz"
print(path.dir(file))
print(path.base(file))
print(path.stem(file))
print(path.ext(file))
print(path.dir("a//b/c"))
print(path.dir("c.txt"))
print(path.dir("/c"))
print(path.dir("a/b/"))
print(path.base("a/b/"))
print(path.base("/"))
print(path.base(""))
print(path.ext(".bashrc") == "")
print(path.stem(".bashrc"))
```

```output
/srv/logs
app.tar.gz
app.tar
.gz
a//b
.
/
a/b
b
/
.
true
.bashrc
```

- Lines 1 to 4 cut `file`. `path.dir` gives `/srv/logs`, `path.base` gives `app.tar.gz`,
  `path.stem` gives `app.tar` and `path.ext` gives `.gz`.
- `path.dir("a//b/c")` makes line 5. The double slash inside the directory stays, so the result
  is `a//b`. Run `path.clean` on it to remove it.
- `path.dir("c.txt")` makes line 6, `"."`, and `path.dir("/c")` makes line 7, `"/"`.
- `path.dir("a/b/")` makes line 8. The final slash counts as an empty last name, so the result
  is `a/b`.
- `path.base("a/b/")` makes line 9. Trailing slashes are ignored, so the result is `b`.
- `path.base("/")` makes line 10, `"/"`, and `path.base("")` makes line 11, `"."`.
- `path.ext(".bashrc") == ""` makes line 12, `true`. The dot at the start of the name is part
  of the name.
- `path.stem(".bashrc")` makes line 13, the whole name.

## Splitting into names

```assay
use path

print(path.parts("/srv//logs/"))
print(path.parts("a/./.."))
print(len(path.parts("")))
```

```output
["/", "srv", "logs"]
["a", ".", ".."]
0
```

- `path.parts("/srv//logs/")` makes line 1. The path is absolute, so the array starts with
  `"/"`. The empty names between and after the slashes are left out.
- `path.parts("a/./..")` makes line 2. Dot names stay, because `path.parts` does not clean.
- `len(path.parts(""))` makes line 3, `0`.
