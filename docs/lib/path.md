# path

`def path = import "path";`

A path is a string. The separator is `/`. No function reads the file system.

- `path.join(a, b, ...)` joins its arguments with one `/` between them and cleans the result. An
  empty argument drops out, and `path.join()` is `""`.
- `path.dir(p)` returns everything before the last name, `"."` when there is none and `"/"` for
  a name in the root.
- `path.name(p)` returns the last name, without trailing slashes, or `""` when the path has none.
- `path.stem(p)` returns the last name without its extension.
- `path.ext(p)` returns the extension of the last name with its dot, or `""` when it has none. A
  dot at the start of a name does not start an extension.
- `path.parts(p)` returns the names of the path as an array, led by `"/"` when the path is
  absolute. Empty names are left out.
- `path.clean(p)` removes each `.` name, resolves each `..` against the name before it, joins
  repeated slashes and drops a final slash. A `..` above the root of an absolute path is
  dropped, and one above a relative path stays. An empty path becomes `"."`.
- `path.is_abs(p)` is `true` when the path starts with `/`.

## Example

```assay
def path = import "path";

def file = path.join("/srv", "site/", "../logs", "app.tar.gz");
printf("?\n", file);
printf("? ? ? ?\n", path.dir(file), path.name(file), path.stem(file), path.ext(file));
printf("?\n", path.parts(file));
printf("? ?\n", path.clean("a/./b//../c/"), path.is_abs(file));
assert(file == "/srv/logs/app.tar.gz", "Expected a joined path");
```
