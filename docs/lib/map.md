# map

A map holds a value for each key and keeps its entries in the order they were added. A key is
any value but `nil` and nan. Numbers are equal keys when their values are equal, strings when
their text is equal, and any other value only when it is the same value.

`["a": 1, "b": 2]` makes a map and `[:]` the empty one. `m[k]` is the value of `k`, or `nil`
when the map has no such key. `m[k] = v` adds or replaces an entry. `#m` is the count.
`for (k in m)` visits the keys and `for (k, v in m)` the keys with their values.

- `m.has(k)` is `true` when the map has the key.
- `m.remove(k)` removes the entry and returns its value, or `nil` when there was none.
- `m.keys()` and `m.values()` return arrays in the order of the entries.
- `m.clear()` removes every entry and returns the map.
- `m.copy()` returns a new map with the same entries.
- `m.merge(other)` adds the entries of `other`, replacing equal keys, and returns the map.

## Example

```lepton
def counts = fun (m: map) -> m.values().all(fun (v) -> type(v) == "number");

def in_stock = fun (shelf: counts): array -> shelf.keys().filter(fun (k) -> shelf[k] > 0);

check in_stock(["tea": 1, "milk": 0]).join() == "tea";

def stock = ["tea": 4, "milk": 0, "rice": 12];
stock["salt"] = 3;
stock.remove("milk");
printf("?\n", in_stock(stock).join(", "));
printf("? has ? entries\n", stock, #stock);
printf("?\n", stock["milk"] ?? "no milk");
```
