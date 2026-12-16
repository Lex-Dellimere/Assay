# fs

`use fs`

A path is a string. A relative path starts at the directory the program was started in. A path
with a NUL byte or of 4096 bytes or more is refused with the failure `"io"`.

- `fs.read(path)` returns the bytes of a file as a string.
- `fs.lines(path)` returns the lines of a file as an array, without their line breaks.
- `fs.write(path, text)` replaces the file with `text`, and makes it when it is missing.
- `fs.append(path, text)` adds `text` at the end of the file, and makes it when it is missing.
- `fs.exists(path)` is `true` when the path names a file or a directory, and `false` for a
  link to nothing.
- `fs.is_dir(path)` is `true` when the path names a directory.
- `fs.list(path)` returns the names in a directory, sorted by bytes.
- `fs.make_dir(path)` makes the directory and each missing directory above it. It does nothing
  when the directory exists.
- `fs.remove(path)` removes a file or an empty directory.
- `fs.rename(from, to)` moves a file, replacing any file at `to`.

Each of these reads or changes the world outside the program, so a `static` or a `lazy` cannot
call them, and the check pass sets aside a function that does. The module binds `fs_exists`,
`fs_is_dir`, `fs_dir_open`, `fs_dir_next`, `fs_mkdir_all`, `fs_remove` and `fs_rmdir` of
[std fs](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/fs.linux.mettle),
and `file_open`, `file_read_at`, `file_write_at` and `file_rename` of
[std file](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/file.linux.mettle).

## Failures

Each function raises a failure when the system refuses. Its message names the function and the
path, and its `data` says why:

- `"not_found"` means the path, or a directory on the way to it, does not exist.
- `"denied"` means the system does not allow it.
- `"exists"` means something is in the way, such as a directory that is not empty.
- `"io"` stands for any other error of the system.

## Writing and reading a file

```assay
use fs
use env

let folder = (env.get("TMPDIR") ?? "/tmp") + "/assay_fs_example"
let notes = folder + "/notes.txt"

fs.make_dir(folder)
fs.write(notes, "first\n")
fs.append(notes, "second\n")
print(fs.lines(notes))
print(fs.list(folder))
print(try fs.read(folder + "/missing.txt") catch e { e.data })
fs.remove(notes)
fs.remove(folder)
print(fs.exists(folder))
```

```output
["first", "second"]
["notes.txt"]
not_found
false
```

- `fs.make_dir(folder)` makes the folder in the temporary directory.
- `fs.write(notes, "first\n")` makes `notes.txt` with one line, and `fs.append(notes, "second\n")`
  adds a second line.
- `fs.lines(notes)` cuts the file at its line breaks, so the first output line is the array of
  the two lines without them.
- `fs.list(folder)` gives the names in the folder, which is the one file.
- `fs.read` of a file that is not there raises a failure. `try ... catch e { e.data }` gives
  its `data`, `"not_found"`, to `print`.
- `fs.remove` removes the file and then the empty folder, so `fs.exists(folder)` is `false`.

## A folder that is not empty

```assay
use fs
use env

let folder = (env.get("TMPDIR") ?? "/tmp") + "/assay_fs_full"
fs.make_dir(folder + "/inner")
print(fs.is_dir(folder), fs.is_dir(folder + "/inner"))
print(try fs.remove(folder) catch e { e.data })
fs.remove(folder + "/inner")
fs.remove(folder)
print(fs.exists(folder))
```

```output
true true
exists
false
```

- `fs.make_dir(folder + "/inner")` makes both folders in one call.
- `fs.is_dir` is `true` for both, which the first output line prints.
- `fs.remove(folder)` fails because `inner` is in it, and the failure `data` is `"exists"`.
- Removing `inner` and then `folder` leaves nothing, so `fs.exists(folder)` is `false`.
