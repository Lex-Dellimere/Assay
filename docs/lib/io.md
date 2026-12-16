# io

`use io`

- `io.write(...)` writes the text of each argument to standard output, with nothing between
  them and no line break at the end.
- `io.warn(...)` writes the same way to standard error.
- `io.flush()` sends what `print`, `io.write` and `io.warn` hold in their buffers to the
  terminal or file now.
- `io.read_line()` returns the next line of standard input without its line break, or `nil`
  at the end of the input. A line break is `\n` or `\r\n`. A NUL byte in a line stays in it.
- `io.read_all()` returns the rest of standard input as one string.

`io.write` and `io.warn` bind `print` and `print_err` of
[std io](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/io.mettle),
`io.flush` calls its `fflush`, and `io.read_line` and `io.read_all` read standard input with
its `getchar` and `fread`.

## Writing

```assay
use io

io.write("total ", 3 + 4, "\n")
io.write([1, 2], " ", "text", "\n")
io.warn("this goes to standard error\n")
io.write()
```

```output
total 7
[1, 2] text
```

- `io.write("total ", 3 + 4, "\n")` writes the three arguments with nothing between them, so
  the first line is `total 7`. The `\n` ends the line, because `io.write` adds none.
- `io.write([1, 2], " ", "text", "\n")` writes the array as `[1, 2]`, then the space and the
  word, and makes the second line.
- `io.warn(...)` writes to standard error, which the output block leaves out.
- `io.write()` with no arguments writes nothing.

## Reading lines

This program reads the input `one`, a line break, `two` and a last line break.

```assay
use io

var count = 0, longest = ""
for {
    let line = io.read_line()
    when { line == nil -> { break } }
    count += 1
    when { len(line) > len(longest) -> { longest = line } }
}
io.write(count, " lines, the longest has ", len(longest), " bytes\n")
print(io.read_line())
print(io.read_all() == "")
```

```output
2 lines, the longest has 3 bytes
nil
true
```

- The `for` loop without a test reads one line on each pass. `io.read_line()` gives `"one"`,
  then `"two"`, then `nil` at the end of the input, and `break` leaves the loop.
- `count` is 2. `"one"` and `"two"` both have 3 bytes, and the first one stays the longest
  because the test is a strict `>`.
- `io.write` prints the first output line.
- `io.read_line()` after the end of the input gives `nil` again, which `print` shows as `nil`.
- `io.read_all()` has nothing left to read and returns the empty string, so the comparison is
  `true`.
