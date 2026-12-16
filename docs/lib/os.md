# os

`use os`

- `os.exit(code)` ends the program at once with an exit status. `code` is 0 when left out.
- `os.run(command, input)` runs a program, waits for it to end and returns a map with the keys
  `"status"`, `"out"` and `"err"`. `input` may be left out.

The command line arguments and the environment are in [env](env.md).

## Running a program

`command` is an array of strings: the program, found on `PATH` when its name has no `/`, and its
arguments. `input` is fed to the standard input of the program. `"status"` is the exit status,
and `"out"` and `"err"` are what the program wrote to standard output and standard error. A
program that a signal ends has the status 128 plus the signal number.

`os.run` raises a failure with the data `"not_found"` when the program does not exist, and with
the data `"io"` when an item of the command holds a NUL byte, because a program receives each
argument as text that ends at a NUL byte. No shell reads the command, so a space or a quote in
an argument needs no care. The module binds `proc_run` and `exit` of
[std process](
https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/process.linux.mettle).

## Feeding a program input

```assay
use os

let sorted = os.run(["sort"], "pear\napple\nfig\n")
for line in sorted["out"].split() {
  print(line)
}
```

```output
apple
fig
pear
```

- `use os` loads the module.
- `os.run(["sort"], ...)` starts `sort` with no arguments and writes the string to its standard
  input. The `\n` after each word ends a line. The call returns when `sort` has ended.
- `sorted["out"]` is the text `sort` wrote: `"apple\nfig\npear\n"`.
- `.split()` cuts that text into an array of lines.
- The `for` loop prints each line, which makes the three lines of output.

## Exit status and error output

```assay
use os

let quit = os.run(["sh", "-c", "exit 3"])
print("status", quit["status"])

let noisy = os.run(["sh", "-c", "echo oops >&2"])
print("status", noisy["status"])
print("err", noisy["err"].split())
```

```output
status 3
status 0
err ["oops"]
```

- The first `os.run` starts `sh` with the arguments `-c` and `exit 3`. The shell runs the
  command `exit 3` and ends with the status 3. The map holds that number under `"status"`, and
  the first line of output prints it.
- The second `os.run` runs `echo oops >&2`, which writes `oops` and a line break to standard
  error. The program ends normally, so its status is 0, which the second line prints.
- `noisy["err"]` is the text `"oops\n"`. `.split()` turns it into the array `["oops"]`, which
  the third line prints. `noisy["out"]` is the empty string.

## A program that does not exist

```assay
use os

let reason = try os.run(["no-such-program"]) catch e { e.data }
print(reason)
```

```output
not_found
```

- `os.run` finds no program named `no-such-program` on `PATH` and raises a failure.
- `try ... catch e { e.data }` catches the failure as `e` and gives the value of its `data`
  field, the string `"not_found"`, to `reason`.
- `print(reason)` prints that string.

## An argument that holds a NUL byte

```assay
use os
use string

let odd = string.from_bytes([97, 0, 98])
let refused = try os.run(["echo", odd]) catch e { e }
print(refused.data)
print(refused.message)
print(os.run(["cat"], odd)["out"] == odd)
```

```output
io
os.run: item 1 of the command holds a NUL byte
true
```

- `string.from_bytes([97, 0, 98])` builds the three bytes `a`, NUL and `b`.
- `os.run(["echo", odd])` would hand `echo` the text `a` and lose the rest, so it raises a
  failure before it starts anything. `refused.data` is `"io"`, the first output line.
- `refused.message` names the item, counted from 0, which makes the second line.
- The input of a program may hold a NUL byte. `cat` writes it back, so the output equals
  `odd` and the comparison is `true`.

## Ending the program

This program is in the file `exit.as`:

```text
use os

print("before")
os.exit(4)
print("after")
```

Run from a shell, it prints one line and gives the shell the status 4:

```text
$ assay exit.as
before
$ echo $?
4
```

- `print("before")` writes the first line.
- `os.exit(4)` writes out what the program has printed and ends it with the status 4. The
  statements after the call do not run, so `after` is never printed.
- The shell keeps the status of the last program in `$?`, and `echo $?` prints it.
