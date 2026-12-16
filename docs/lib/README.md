# Library

Seven functions are visible in every program. The methods of strings, arrays and maps need no
`use`. The other modules load with `use name` at the top of a file.

```mermaid
flowchart LR
  builtins["built in functions<br/>assert print len str num type error"]
  always["always visible"] ==> builtins
  always ==> methods["methods<br/>string, array, map"]
  uses["use name"] ==> math & io & fs & time & env & os & json & regex
  uses ==> path & url & csv & cli & bytes & hash
  uses ==> utf8 & sys & term & net & http & gc & memory
```

- [Built in functions](builtins.md)
- [string](string.md)
- [array](array.md)
- [map](map.md)
- [math](math.md)
- [io](io.md)
- [fs](fs.md)
- [time](time.md)
- [env](env.md)
- [os](os.md)
- [json](json.md)
- [regex](regex.md)
- [path](path.md)
- [url](url.md)
- [csv](csv.md)
- [cli](cli.md)
- [bytes](bytes.md)
- [hash](hash.md)
- [utf8](utf8.md)
- [sys](sys.md)
- [term](term.md)
- [net](net.md)
- [http](http.md)
- [gc](gc.md)
- [memory](memory.md)

A library function that gets an argument of the wrong kind raises a fault, which ends the
program. A function that depends on the world outside the program raises a failure when that
world says no, and `try` catches it. The `data` of such a failure for `fs`, `os` and `sys` is
one of `"not_found"`, `"denied"`, `"exists"` and `"io"`. The page of each other module lists its
own.

During the check pass `print`, `io.write` and `io.warn` print nothing, and a call to any
function of `io`, `fs`, `time`, `env`, `os`, `sys`, `term`, `net`, `http` or `gc` that reads or
changes the outside world, or to `math.random` or `math.seed`, sets the function under check
aside.
