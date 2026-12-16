# sys

`use sys`

- `sys.cpus()` returns the number of processors that are online.
- `sys.memory()` returns a map with `"total"`, the memory of the machine in bytes, and
  `"free"`, the bytes that programs can still take.
- `sys.host()` returns the name of the machine.
- `sys.os()` returns `"linux"`.
- `sys.kernel()` returns the release of the kernel, such as `"6.12.0"`.
- `sys.arch()` returns the kind of processor, such as `"x86_64"` or `"aarch64"`.
- `sys.uptime()` returns the seconds since the machine started.
- `sys.load()` returns an array of the load averages over one, five and fifteen minutes.
- `sys.pid()` returns the process id of the program.
- `sys.user()` returns the name of the user that runs the program, or the user id as text when
  no name goes with it.
- `sys.disk(path)` returns a map with `"total"` and `"free"`, the bytes on the file system that
  holds `path` and the bytes that a user can still write there.
- `sys.exe()` returns the path of the running interpreter.

Each of these reads the machine or the process, so a `static` or a `lazy` cannot call them, and
the check pass sets aside a function that does. Only `sys.disk` takes an argument.

`sys.pid` calls `proc_pid` of
[std process](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/process.mettle)
and `sys.exe` calls `fs_readlink` of
[std fs](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/fs.mettle) on
`/proc/self/exe`. Mettle's stdlib has no function for the other ten. `sys.os` and `sys.arch`
return the name of the build target, `sys.disk` calls the kernel's `statfs`, and the rest read a
file in `/proc` or `/etc/passwd` with `read_file` of std fs. A call that reads a file costs
fuel for the bytes it reads.

## Failures

Each function raises a failure when the system will not tell. `sys.disk` and `sys.exe` use the
data of the `fs` functions, `"not_found"`, `"denied"`, `"exists"` and `"io"`, and the other
functions use `"io"`.

## Machine

```assay
use sys

let memory = sys.memory()
print(sys.os())
print(sys.arch() == "x86_64" or sys.arch() == "aarch64")
print(sys.cpus() >= 1)
print(len(sys.host()) > 0, len(sys.kernel()) > 0)
print(memory["free"] <= memory["total"])
print(len(sys.load()))
print(sys.uptime() > 0)
```

```output
linux
true
true
true true
true
3
true
```

- `let memory = sys.memory()` holds a map with `"total"` and `"free"`.
- `print(sys.os())` makes line 1, `linux`.
- `print(sys.arch() == ...)` makes line 2. The processor is one of the two kinds the interpreter
  runs on, so the answer is `true`.
- `print(sys.cpus() >= 1)` makes line 3. A running program has at least one processor.
- `print(len(sys.host()) > 0, len(sys.kernel()) > 0)` makes line 4. The machine name and the
  kernel release are not empty.
- `print(memory["free"] <= memory["total"])` makes line 5. The memory that programs can still
  take fits in the memory of the machine.
- `print(len(sys.load()))` makes line 6, the three averages.
- `print(sys.uptime() > 0)` makes line 7.

## Disk

```assay
use sys

let disk = sys.disk("/")
print(disk["total"] > 0)
print(disk["free"] <= disk["total"])
print(sys.disk(".")["total"] > 0)
print(try sys.disk("/no/such/place") catch e { e.data })
```

```output
true
true
true
not_found
```

- `let disk = sys.disk("/")` holds the sizes of the file system that holds the root.
- `print(disk["total"] > 0)` makes line 1, `true`.
- `print(disk["free"] <= disk["total"])` makes line 2, `true`.
- `print(sys.disk(".")["total"] > 0)` makes line 3. Any path on a file system works, and `.` is
  the folder of the program.
- `print(try sys.disk("/no/such/place") catch e { e.data })` makes line 4. The path does not
  exist, the call fails and `e.data` is `"not_found"`.

## Process

```assay
use sys
use fs

print(sys.pid() > 0)
print(len(sys.user()) > 0)
print(sys.exe()[0] == '/')
print(fs.exists(sys.exe()))
```

```output
true
true
true
true
```

- `print(sys.pid() > 0)` makes line 1. A process id is a positive whole number.
- `print(len(sys.user()) > 0)` makes line 2. The user has a name, or the user id as text.
- `print(sys.exe()[0] == '/')` makes line 3. The path of the interpreter is absolute.
- `print(fs.exists(sys.exe()))` makes line 4. The file is there.
