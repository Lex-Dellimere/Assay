# Library

Seven functions are visible in every program. The methods of strings, arrays and maps need no
import. The other modules load with `import "name"`.

```mermaid
flowchart LR
  builtins["built in functions<br/>assert printf fmt str num type error"]
  always["always visible"] ==> builtins
  always ==> methods["methods<br/>string, array, map"]
  import["import \"name\""] ==> math & io & fs & time & os & json & regex
```

- [Built in functions](builtins.md)
- [string](string.md)
- [array](array.md)
- [map](map.md)
- [math](math.md)
- [io](io.md)
- [fs](fs.md)
- [time](time.md)
- [os](os.md)
- [json](json.md)
- [regex](regex.md)

A library function that gets an argument of the wrong kind raises a fault, which ends the
program. A function that depends on the world outside the program raises a failure when that
world says no, and `try` catches it. The `data` of such a failure is one of `"not_found"`,
`"denied"`, `"exists"` and `"io"`.

During the check pass `printf`, `io.write` and `io.warn` print nothing, and a call to any
function of `io`, `fs`, `time` or `os` that reads or changes the outside world, or to
`math.random` or `math.seed`, sets the function under check aside.
