# map

A map holds a value for each key and keeps its entries in the order they were added. A key is
any value but `nil` and nan. Numbers are equal keys when their values are equal, strings when
their text is equal, and any other value only when it is the same value.

`["a": 1, "b": 2]` makes a map and `[:]` the empty one. `m[k]` is the value of `k`, or `nil`
when the map has no such key. `m[k] = v` adds or replaces an entry. `len(m)` is the
count. `for k in m` visits the keys and `for k, v in m` the keys with their values.

- `m.has(k)` is `true` when the map has the key.
- `m.remove(k)` removes the entry and returns its value, or `nil` when there was none.
- `m.keys()` and `m.values()` return arrays in the order of the entries.
- `m.clear()` removes every entry and returns the map.
- `m.copy()` returns a new map with the same entries.
- `m.merge(other)` adds the entries of `other`, replacing equal keys, and returns the map.

## Example

```assay
type counts = map where it.values().all(fn (v) { type(v) == "number" })

fn in_stock(shelf: counts) -> array { shelf.keys().filter(fn (k) { shelf[k] > 0 }) }

check in_stock(["tea": 1, "milk": 0]).join() == "tea"

let stock = ["tea": 4, "milk": 0, "rice": 12]
stock["salt"] = 3
stock.remove("milk")
print(in_stock(stock).join(", "))
print("{stock} has {len(stock)} entries")
print(stock["milk"] ?? "no milk")
```
