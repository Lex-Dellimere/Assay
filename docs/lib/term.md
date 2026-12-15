# term

`def term = import "term";`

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

## Example

```assay
def term = import "term";

printf("terminal: ?\n", term.is_tty());
printf("?\n", term.style("done", "bold green"));
def mode = try term.raw(true) catch (e) e.data;
var count = 0;
loop (nil; true; nil) {
    def k = term.key();
    cond { ?k || k == "q": { break; } }
    count += 1;
}
term.raw(false);
printf("? keys, raw mode: ?\n", count, mode);
```
