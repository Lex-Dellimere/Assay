# json

`def json = import "json";`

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
  where the text stops being JSON. Text nested more than 200 levels deep fails the same way.
- `json.text` raises a failure with the data `"bad_value"` for a value with no JSON form: an
  object, a function, nan, an infinity, or a map key that is not a string.

## Example

```lepton
def json = import "json";

def order = json.parse("{\"item\": \"tea\", \"count\": 2, \"tags\": [\"hot\", null]}");
printf("? x ?\n", order["count"], order["item"]);
order["count"] += 1;
printf("?\n", json.text(order));
printf("?\n", json.text(["a": [1, 2]], 2));
printf("?\n", try json.parse("[1, 2") catch (e) e.message);
```
