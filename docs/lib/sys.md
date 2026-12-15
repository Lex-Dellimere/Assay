# sys

`def sys = import "sys";`

Each function reads the machine or the process. No function takes an argument except
`sys.disk`.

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

## Failures

Each function raises a failure when the system will not tell. `sys.disk` uses the data of the
`fs` functions, `"not_found"`, `"denied"`, `"exists"` and `"io"`, and the other functions use
`"io"`.

## Example

```assay
def sys = import "sys";

def memory = sys.memory();
def disk = sys.disk("/");
printf("? on ?\n", sys.os(), sys.arch());
printf("at least one processor: ?\n", sys.cpus() >= 1);
printf("free memory fits in total memory: ?\n", memory["free"] <= memory["total"]);
printf("free disk space fits in total disk space: ?\n", disk["free"] <= disk["total"]);
printf("three load averages: ?\n", #sys.load() == 3);
printf("? ? ?\n", sys.pid() > 0, #sys.host() > 0, #sys.user() > 0);
printf("?\n", try sys.disk("/no/such/place") catch (e) e.data);
```
