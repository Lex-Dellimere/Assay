# json

`use json`

- `json.parse(text)` returns the value that the JSON text holds.
- `json.text(value, indent)` returns the value as JSON text. With an `indent` above 0 each
  item goes on its own line, indented by that many spaces a level. `indent` is 0 when left out.

```mermaid
flowchart LR
  object["JSON object"] <==> map
  list["JSON array"] <==> array
  string["JSON string"] <==> str["string"]
  number["JSON number"] <==> num["number"]
  bool["true, false"] <==> boolean
  null <==> nil
```

A map keeps the order of the keys in the text. A key that appears twice keeps its first place
and takes the last value. `\u` escapes become UTF-8 bytes, and a pair of surrogate escapes
becomes one character.

A number reads as a 64 bit float, the nearest one to the digits in the text, so `-0` reads as
negative zero and a whole number is exact up to 2^53. A number outside the range of a float
fails, and one too small to hold reads as 0.

`json.text` writes a number as `print` does, in the shortest form that reads back as the same
float, so `100` stays `100` and `1e30` stays `1e30`. Negative zero is `-0`. It writes a string
as UTF-8, with `"`, `\` and the control characters escaped, and it fails on bytes that are not
UTF-8.

## Failures

- `json.parse` raises a failure with the data `"syntax"` and a message that names the byte
  where the text stops being JSON. Text nested more than 128 levels deep fails the same way,
  and so do a lone surrogate escape, a raw control character in a string, a number that
  starts with 0 and another digit, and a number too large for a float.
- `json.text` raises a failure with the data `"bad_value"` for a value with no JSON form: a
  record, a function, nan, an infinity, a map key that is not a string, a string that is not
  UTF-8, or a value nested more than 200 levels deep or that holds itself.

The module binds the `json` package, a strict reader of RFC 8259 text, and the JSON writer of
the `codec` package.

## Reading and writing

```assay
use json

let order = json.parse("\{\"item\": \"tea\", \"count\": 2, \"tags\": [\"hot\", null]}")
print(order["count"], "x", order["item"])
order["count"] += 1
print(json.text(order))
print(json.text(["a": [1, 2]], 2))
```

```output
2 x tea
{"item":"tea","count":3,"tags":["hot",null]}
{
  "a": [
    1,
    2
  ]
}
```

- `json.parse(...)` turns the text into a map with the keys `item`, `count` and `tags`.
- `print(order["count"], "x", order["item"])` makes line 1.
- `order["count"] += 1` changes the map, and `json.text(order)` writes it on one line, which
  makes line 2.
- `json.text(["a": [1, 2]], 2)` writes the map with an indent of 2 spaces, which makes lines 3
  to 8.

## Numbers and keys

```assay
use json

print(1 / json.parse("-0"))
print(json.text([-0.0, 100, 0.5, 1e30]))
let twice = json.parse("\{\"a\": 1, \"b\": 2, \"a\": 3}")
print(twice.keys().join(","), twice["a"])
print(try json.parse("1e400") catch e { e.message })
```

```output
-inf
[-0,100,0.5,1e30]
a,b 3
json.parse: a number too large at byte 5
```

- `json.parse("-0")` reads negative zero, so one divided by it is negative infinity, which
  makes line 1.
- `json.text([-0.0, 100, 0.5, 1e30])` makes line 2. A whole number has no fraction and a large
  one uses an exponent.
- The text with two keys `a` gives a map with the keys `a` and `b` in that order. The second
  `a` replaces the value 1, so `twice["a"]` is 3. That makes line 3.
- `1e400` is larger than any float, so the parse fails and `e.message` makes line 4.

## Failed reads and writes

```assay
use json

print(try json.parse("[1, 2") catch e { e.message })
print(try json.parse("\{\"a\" 1}") catch e { e.message })
print(try json.parse("[1] 2") catch e { e.data })
print(try json.text([1: 2]) catch e { e.message })
print(try json.text(fn () { 1 }) catch e { e.message })
```

```output
json.parse: the text ends early at byte 5
json.parse: unexpected byte at byte 5
syntax
json.text: a key must be a string
json.text: cannot write function
```

- The first parse stops at the end of the text, byte 5, while the array is open.
- The second parse stops at byte 5, the `1` where a colon belongs.
- The third parse fails on the `2` after the complete array, and `e.data` is `"syntax"`.
- `json.text([1: 2])` has a number as a key, so the write fails with that message.
- A function has no JSON form, so the last write fails with its message.
