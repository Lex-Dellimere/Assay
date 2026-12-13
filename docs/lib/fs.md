# fs

`def fs = import "fs";`

A path is a string. A relative path starts at the directory the program was started in.

- `fs.read(path)` returns the bytes of a file as a string.
- `fs.lines(path)` returns the lines of a file as an array, without their line breaks.
- `fs.write(path, text)` replaces the file with `text`, and makes it when it is missing.
- `fs.append(path, text)` adds `text` at the end of the file, and makes it when it is missing.
- `fs.exists(path)` is `true` when the path names a file or a directory.
- `fs.is_dir(path)` is `true` when the path names a directory.
- `fs.list(path)` returns the names in a directory, sorted by bytes.
- `fs.make_dir(path)` makes the directory and each missing directory above it.
- `fs.remove(path)` removes a file or an empty directory.
- `fs.rename(from, to)` moves a file, replacing any file at `to`.

## Failures

Each function raises a failure when the system refuses. Its message names the function and the
path, and its `data` says why:

- `"not_found"` means the path, or a directory on the way to it, does not exist.
- `"denied"` means the system does not allow it.
- `"exists"` means something is in the way, such as a directory that is not empty.
- `"io"` stands for any other error of the system.

## Example

```lepton
def fs = import "fs", os = import "os";

def folder = (os.env("TMPDIR") ?? "/tmp") + "/lepton_fs_example";
def notes = folder + "/notes.txt";

fs.make_dir(folder);
fs.write(notes, "first\n");
fs.append(notes, "second\n");
printf("?\n", fs.lines(notes));
printf("?\n", fs.list(folder));
printf("?\n", try fs.read(folder + "/missing.txt") catch (e) e.data);
fs.remove(notes);
fs.remove(folder);
```
