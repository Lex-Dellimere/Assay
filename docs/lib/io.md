# io

`def io = import "io";`

- `io.write(...)` writes the text of each argument to standard output, with nothing between
  them and no line break at the end.
- `io.warn(...)` writes the same way to standard error.
- `io.read_line()` returns the next line of standard input without its line break, or `nil`
  at the end of the input.
- `io.read_all()` returns the rest of standard input as one string.

## Example

```lepton
def io = import "io";

var count = 0, longest = "";
loop (nil; true; nil) {
    def line = io.read_line();
    cond { ?line: { break; } }
    count += 1;
    cond { #line > #longest: { longest = line; } }
}
io.write(count, " lines, the longest has ", #longest, " bytes\n");
```
