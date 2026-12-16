# term

`use term`

These functions use standard input and standard output as a terminal.

- `term.is_tty()` is `true` when standard output is a terminal.
- `term.size()` returns a map with `"rows"` and `"cols"`, the size of the terminal in
  character cells.
- `term.style(text, look)` returns `text` wrapped in the escape codes of `look`. `look` is words
  with spaces between them. The words are `bold dim italic underline reverse`, the colours
  `black red green yellow blue magenta cyan white`, and `on_` before a colour for a background.
  `text` comes back as it was when standard output is not a terminal or `look` is empty.
- `term.clear()` clears the screen and moves the cursor to the top left.
- `term.move(row, col)` moves the cursor. The top left cell is row 1 and column 1.
- `term.cursor(show)` shows the cursor when `show` is `true` and hides it when it is `false`.
- `term.raw(on)` turns raw mode on or off for standard input. In raw mode a key arrives as soon
  as it is pressed, nothing is echoed, ctrl-c is a key and a `\n` in the output moves down
  without returning to the first column, so write `\r\n`.
- `term.key()` reads one key and returns its name, or `nil` at the end of the input.

`term.clear`, `term.move` and `term.cursor` write nothing when standard output is not a
terminal. `term.style` raises a fault for a word that is not in the list, whatever the output.
`term.move` raises a fault for a row or column below 1.

`term.is_tty`, `term.size` and `term.raw` bind
[std term](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/term.mettle) and
[std term_os](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/term_os.mettle):
`term_is_tty` on standard output, `term_size` on standard output, then standard error, then
standard input, and `term_raw_begin` and `term_raw_end` on standard input. Mettle has no
counterpart for `term.style`, `term.clear`, `term.move`, `term.cursor` and `term.key`, so
Assay writes the escape codes and reads the keys itself. Each of these reads or changes the
world outside the program, so a `static` or a `lazy` cannot call them.

The terminal goes back to how it was when the program ends, by any end of the program: the last
line, `os.exit`, an error that nothing caught, and the signals SIGHUP, SIGINT and SIGTERM. Raw
mode is off then and the cursor is shown.

## Key names

`term.key()` gives one of these strings.

- A printable character is the character itself, as in `"a"`, `"Z"`, `"?"` and `"\xC3\xA9"`.
- `"enter"`, `"tab"`, `"space"`, `"backspace"` and `"escape"`.
- `"up"`, `"down"`, `"left"` and `"right"`.
- `"home"`, `"end"`, `"page_up"`, `"page_down"` and `"delete"`.
- `"ctrl-a"` to `"ctrl-z"`, except the ones that are also `"tab"`, `"enter"` and `"backspace"`.
- `"f1"` to `"f12"`.

Holding shift or ctrl with an arrow or function key gives the name of the key alone. A key
that has no name here is skipped.

## Failures

`term.size` and `term.raw` raise a failure with the data `"not_tty"` when no terminal is there.
`term.raw` and `term.key` raise a failure with the data `"io"` when the system refuses.

## Without a terminal

```assay
use term

print(term.is_tty())
print(try term.size() catch e { e.data })
print(try term.raw(true) catch e { e.data })
print(term.style("done", "bold green"))
term.move(2, 5)
term.clear()
print("still here")
```

```output
false
not_tty
not_tty
done
still here
```

- `term.is_tty()` is `false` because the docs test pipes standard output. This makes line 1.
- `term.size()` finds no terminal on standard output, standard error or standard input, so it
  raises `"not_tty"` and the `catch` turns the failure data into line 2.
- `term.raw(true)` fails the same way on standard input, which makes line 3.
- `term.style("done", "bold green")` returns the text as it was, since no terminal is there.
  This is line 4.
- `term.move(2, 5)` and `term.clear()` write nothing, so no escape code reaches the output.
- `print("still here")` makes line 5.

## Reading keys

```assay
use term

var names = []
for {
    let k = term.key()
    when { k == nil -> { break } }
    names.push(k)
}
print(names.join(" "))
```

```output
o n e enter t w o enter
```

- `var names = []` collects the keys.
- `term.key()` reads one byte sequence from standard input at a time. The docs test gives the
  program the input `one` and `two`, each followed by a newline.
- `when { k == nil -> { break } }` leaves the loop at the end of the input.
- `names.join(" ")` makes the one line of output. The letters come as themselves and each
  newline is the key `"enter"`.

## Counting keys in raw mode

```assay
use term

let mode = try term.raw(true) catch e { e.data }
var count = 0
for {
    let k = term.key()
    when { k == nil or k == "q" -> { break } }
    count += 1
}
term.raw(false)
print("{count} keys, raw mode: {mode}")
```

```output
8 keys, raw mode: not_tty
```

- `term.raw(true)` fails on the piped input of the docs test, and the `catch` keeps the data
  `"not_tty"` in `mode`. On a terminal it succeeds, returns `nil` and `mode` is `nil`.
- The loop reads keys until the input ends or the key is `"q"`. The input is `one` and `two`,
  each with a newline, which is 8 keys.
- `term.raw(false)` turns raw mode off. It does nothing when raw mode was never on.
- The last line prints the count and the mode, which makes the one line of output.
