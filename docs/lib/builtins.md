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
  `"record"`, `"task"`, `"channel"`, `"pointer"` or `"function"`. A value of an alternative that
  carries a value gives the name of its choice.
- `error(message, data)` raises a failure with a message and any value as its data. `data` may
  be left out. `error(e)` raises a caught failure `e` again with its first place and trace.
- `channel(capacity)` makes a channel that tasks send values through. See
  [tasks and channels](../reference.md#tasks-and-channels).

## Printing and text

`print` and `str` make the same text for a value. A number prints as the shortest text that
reads back as the same number, such as `3`, `1.5` or `1e21`. `nil`, `true` and `false` print as
written. A string prints as it is at the top level and in quotes inside an array, a map or a
record. An array prints as `[1, "a"]`, a map as `["a": 1]` and the empty map as `[:]`. A record
prints as `point { x: 1, y: 2 }`, a description of a type as `description` and a function as
`function`.

```assay
type point = { x: num, y: num }

let p = point { x: 1, y: 2 }
let tea = ["name": "tea", "tags": ["hot", "green"], "stock": [3, nil]]
print("tea", 2.5, true, nil)
print()
print(p, [p, "q"])
print(str(tea))
let text = str("plain")
print(len(text), len(str(tea)))
```

```output
tea 2.5 true nil

point { x: 1, y: 2 } [point { x: 1, y: 2 }, "q"]
["name": "tea", "tags": ["hot", "green"], "stock": [3, nil]]
5 60
```

- `type point = { x: num, y: num }` defines a record type with two fields.
- `let p = point { x: 1, y: 2 }` makes one record of it.
- `let tea = [...]` makes a map whose `"tags"` value is an array and whose `"stock"` value is
  an array that holds a number and `nil`.
- `print("tea", 2.5, true, nil)` writes the text of each argument with one space between them.
  It makes output line 1, `tea 2.5 true nil`. The string `"tea"` has no quotes because it is an
  argument of `print` itself.
- `print()` has no arguments and writes the line break alone. It makes the empty output line 2.
- `print(p, [p, "q"])` makes output line 3. The record prints with its type name and its
  fields. The same record inside the array prints the same way, and the string `"q"` inside
  the array gets quotes.
- `print(str(tea))` makes output line 4. `str` turns the map into one string, and every
  string inside the map, at any depth, is in quotes. The nested arrays print in brackets and
  `nil` prints as `nil`.
- `let text = str("plain")` returns the string it was given, so `text` is `plain` without
  quotes.
- `print(len(text), len(str(tea)))` makes output line 5. `plain` has 5 bytes and the text of
  `tea` in line 4 has 60.

## Numbers and kinds of value

`num` reads text and `type` names the kind of a value. `num` gives `nil` for any text that is
no single number, so a program can supply a default with `??`. A call with an argument that is
no string, such as `num(5)`, is a fault.

```assay
print(num("12.50"), num("  -2e3 "), num("0x1F"), num("0b101"))
print(num("12px"), num(""), num("1,5"), num("1.5.2"))
let width = num("abc") ?? 80
print(width)
print(type(width), type("s"), type(true), type(nil))
print(type([1]), type(["a": 1]), type(fn (n) { n }), type(channel(1)))
```

```output
12.5 -2000 31 5
nil nil nil nil
80
number string boolean nil
array map function channel
```

- The first `print` makes output line 1. `num("12.50")` is `12.5`. `num("  -2e3 ")` skips the white
  space around the text and reads a sign and an exponent, which gives `-2000`. `num("0x1F")`
  reads hex and gives `31`. `num("0b101")` reads binary and gives `5`.
- The second `print` makes output line 2. Each of the four texts is no single number, so each
  gives `nil`: `"12px"` has letters after the digits, `""` has no digits, `"1,5"` has a comma
  and `"1.5.2"` has two points.
- `let width = num("abc") ?? 80` gets `nil` from `num` because `"abc"` is no number, and `??`
  takes `80` in its place. `print(width)` makes output line 3.
- `print(type(width), ...)` makes output line 4. The kinds are `"number"`, `"string"`,
  `"boolean"` and `"nil"`.
- The last `print` makes output line 5. A one item array has the kind `"array"`, a map has
  `"map"`, a function written with `fn` has `"function"` and `channel(1)` has `"channel"`.

A call of `num` with a number stops the program:

```text
ne.as:1:10: error: num: argument 1 must be a string, not number
   │
 1 │ print(num(5))
   │          ^
  in top level (ne.as:1)
```

## Errors and assertions

`error` raises a failure that `try` catches. The caught value is a record with the fields
`message`, `file`, `line`, `trace` and `data`. `assert` raises a fault, which `try` does not
catch, so a failed `assert` ends the program.

```assay
let stock = 3
assert(stock > 0, "no tea left")
assert(type(stock) == "number")
let caught = try error("out of stock", ["item": "tea"]) catch e { e }
print(caught.message, caught.data, caught.data["item"])
fn restock() -> nil {
    try {
        error("shelf empty")
    } catch e {
        error(e)
    }
}
let outer = try restock() catch e { e.message }
print(outer)
let bare = try error("no data") catch e { e.data }
print(bare)
```

```output
out of stock ["item": "tea"] tea
shelf empty
nil
```

- `assert(stock > 0, "no tea left")` tests `3 > 0`, which is `true`, so nothing happens and
  nothing prints. `assert(type(stock) == "number")` passes the same way with no message.
- `let caught = try error(...) catch e { e }` raises a failure with the message
  `"out of stock"` and a map as its data. `catch e { e }` returns the caught record.
- `print(caught.message, caught.data, caught.data["item"])` makes output line 1. It reads the
  message, the whole data map and one entry of it.
- `fn restock() -> nil { ... }` catches its own failure `"shelf empty"` and calls `error(e)`.
  That raises the same failure again, with the place and trace of the first `error` call.
- `let outer = try restock() catch e { e.message }` catches the failure raised again and
  returns its message. `print(outer)` makes output line 2, `shelf empty`.
- `error("no data")` has no second argument, so the `data` field is `nil`. `print(bare)`
  makes output line 3.

A failed `assert` writes its message with the place and exits with status 1:

```text
check.as:2:7: error: no tea left
   │
 2 │ assert(stock > 0, "no tea left")
   │       ^
  in top level (check.as:2)
```

Without a message, the text of the fault is `assert failed`.

## Length

`len` takes a string, an array, a map or a channel. A string counts bytes, so a letter outside
ASCII counts as more than one. Any other value is an error at load when its kind is known, and
a fault when it is not.

```assay
let ch = channel(3)
ch.send(1)
ch.send("two")
print(len("héllo"), len(""))
print(len([1, 2, 3]), len(["a": 1, "b": 2]), len(ch))
print(ch.receive(), len(ch))
```

```output
6 0
3 2 2
1 1
```

- `channel(3)` makes a channel that holds up to 3 values. Two `send` calls put the number `1`
  and the string `"two"` in it, and neither waits because there is room.
- `print(len("héllo"), len(""))` makes output line 1. `é` takes 2 bytes in UTF-8, so `héllo`
  has 6 bytes, and the empty string has 0.
- `print(len([1, 2, 3]), len(["a": 1, "b": 2]), len(ch))` makes output line 2. The array has 3
  items, the map has 2 entries and the channel holds 2 values.
- `print(ch.receive(), len(ch))` makes output line 3. `ch.receive()` takes the oldest value,
  `1`, out of the channel, so `len(ch)` is then 1.

```text
load.as:1:7: error: cannot take the length of number
   │
 1 │ print(len(5))
   │       ^
```

## Channels and tasks

`channel(capacity)` makes a channel. The capacity is a whole number from 0 up and may be left
out, which gives 0. A channel has the methods `send`, `receive` and `close`. `spawn f(args)` is
a keyword that starts a call as a task and gives a task value, which has the methods `wait` and
`done`. The [reference](../reference.md#tasks-and-channels) holds the rules of both.

```assay
fn feed(out: any, count: int) -> nil where type(out) == "channel" {
    for i in 0..count { out.send(i * i) }
    out.close()
}

let numbers = channel(2)
let feeder = spawn feed(numbers, 4)
print(type(numbers), type(feeder))
var total = 0
for v in numbers { total += v }
print(total, len(numbers))
feeder.wait()
print(feeder.done())
let late = try numbers.receive() catch e { e.data }
print(late)
```

```output
channel task
14 0
true
closed
```

- `fn feed(out, count)` sends the squares of `0` up to `count - 1` through `out`, then
  closes `out`.
- `let numbers = channel(2)` makes a channel with room for two values.
- `let feeder = spawn feed(numbers, 4)` starts `feed` on another thread and gives a task at
  once. `print(type(numbers), type(feeder))` makes output line 1.
- `for v in numbers { total += v }` takes values until the channel is closed and empty. It
  adds `0`, `1`, `4` and `9`. `print(total, len(numbers))` makes output line 2: the total is
  `14` and no value waits.
- `feeder.wait()` returns the result of `feed` once it has ended. `print(feeder.done())` makes
  output line 3.
- `numbers.receive()` on a channel that is closed and empty raises a failure whose data is
  `"closed"`. `try` catches it, and `print(late)` makes output line 4.

A capacity that is not a whole number from 0 up is a fault:

```text
ch.as:1:16: error: channel: the capacity must be a whole number from 0 up
   │
 1 │ let c = channel(-1)
   │                ^
  in top level (ch.as:1)
```
