# Built in functions

These names are visible in every file. No definition may reuse them.

- `assert(test, message)` raises a fault with `message` unless `test` is `true`. `message` may
  be left out.
- `print(...)` writes the text of each argument to standard output, with one space between
  them and a line break at the end. `print()` writes the line break alone.
- `len(x)` returns the count of the bytes of a string, the items of an array, the entries of a
  map or the values that wait in a channel.
- `str(x)` returns the text of a value.
- `num(text)` returns the number written in `text`, or `nil` when `text` is not one number. It
  reads a decimal with an optional sign, fraction and exponent, `0x` hex and `0b` binary, and
  it ignores white space around the number.
- `type(x)` returns `"number"`, `"string"`, `"boolean"`, `"nil"`, `"array"`, `"map"`,
  `"record"`, `"task"`, `"channel"`, `"pointer"` or `"function"`.
- `error(message, data)` raises a failure with a message and any value as its data. `data` may
  be left out. `error(e)` raises a caught failure `e` again with its first place and trace.
- `channel(capacity)` makes a channel that tasks send values through. See
  [tasks and channels](../reference.md#tasks-and-channels).

## The text of a value

- A number prints as the shortest text that reads back as the same number: `3`, `1.5`, `1e21`.
- `nil`, `true` and `false` print as written.
- A string prints as it is. Inside an array or a map it prints in quotes.
- An array prints as `[1, "a"]` and a map as `["a": 1]`. The empty map prints as `[:]`.
- A record prints as `point { x: 1, y: 2 }`, a description of a type as `description` and a
  function as `function`.

## Example

```assay
let price = num("12.50")
assert(type(price) == "number", "Expected a number")
let item = "tea"
print("{item} costs {price}")
print(item, len(item))
print(str([1, "two", ["k": nil]]))
let reason = try error("out of stock", ["item": "tea"]) catch e { e.data["item"] }
print(reason)
```
