# json

`use json`

- `json.parse(text)` returns the value that the JSON text holds.
- `json.text(value, indent)` returns the value as JSON text. With an `indent` above 0 each
  item goes on its own line, indented by that many spaces a level.

```mermaid
flowchart LR
  object["JSON object"] <==> map
  list["JSON array"] <==> array
  string["JSON string"] <==> str["string"]
  number["JSON number"] <==> num["number"]
  bool["true, false"] <==> boolean
  null <==> nil
```

A map keeps the order of the keys in the text. `\u` escapes become UTF-8 bytes.

## Failures

- `json.parse` raises a failure with the data `"syntax"` and a message that names the byte
  where the text stops being JSON. Text nested more than 200 levels deep fails the same way,
  and so do a lone surrogate escape, a raw control character in a string, a number that
  starts with 0 and another digit, and a number too large for a float.
- `json.text` raises a failure with the data `"bad_value"` for a value with no JSON form: an
  record, a function, nan, an infinity, a map key that is not a string, or a value nested more
  than 200 levels deep or that holds itself.

## Example

```assay
use json

let order = json.parse("\{\"item\": \"tea\", \"count\": 2, \"tags\": [\"hot\", null]}")
print(order["count"], "x", order["item"])
order["count"] += 1
print(json.text(order))
print(json.text(["a": [1, 2]], 2))
print(try json.parse("[1, 2") catch e { e.message })
```
