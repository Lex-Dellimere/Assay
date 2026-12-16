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

## Reading entries

```assay
let ages = ["ana": 31, "bo": 27]
print(ages["ana"])
print(ages["cy"])
print(ages["cy"] ?? 0)
print(ages.has("bo"), ages.has("cy"))
let gone = ages.remove("bo")
print(gone, ages.remove("bo"))
print(len(ages))
```

```output
31
nil
0
true false
27 nil
1
```

- `let ages = ...` makes a map of two entries.
- `print(ages["ana"])` prints the value of the key, `31`.
- `print(ages["cy"])` prints `nil`, because the map has no such key and a read never faults.
- `print(ages["cy"] ?? 0)` prints `0`. `??` gives its right side when the left side is `nil`.
- `print(ages.has("bo"), ages.has("cy"))` prints `true false`. `has` tests for the key itself,
  so it also tells a key that holds a value from a key that is missing.
- `ages.remove("bo")` deletes the entry and returns its value, which `gone` holds.
- `print(gone, ages.remove("bo"))` prints `27 nil`. The second removal finds no entry and
  returns `nil`.
- `print(len(ages))` prints `1`, the one entry left.

## Counting and looping

```assay
let words = ["pear", "fig", "pear", "plum", "fig", "pear"]
var tally = [:]
for w in words {
  tally[w] = (tally[w] ?? 0) + 1
}
print(tally)
print(tally.keys())
print(tally.values())
tally["fig"] = 9
tally.remove("pear")
tally["pear"] = 1
for k, v in tally {
  print("{k} = {v}")
}
```

```output
["pear": 3, "fig": 2, "plum": 1]
["pear", "fig", "plum"]
[3, 2, 1]
fig = 9
plum = 1
pear = 1
```

- `var tally = [:]` starts with the empty map.
- The first `for` reads each word. `tally[w] ?? 0` is the count so far, or `0` for a new word,
  and the assignment stores that count plus one. A new key goes to the end of the map.
- `print(tally)` makes the first output line. Keys come back in the order they were added:
  `pear`, then `fig`, then `plum`. The word `pear` came up three times and kept its first
  place.
- `tally.keys()` and `tally.values()` make the second and third lines. Both arrays follow the
  order of the entries, so the third line holds the counts of the second line in turn.
- `tally["fig"] = 9` replaces the value of an existing key. The entry keeps its place.
- `tally.remove("pear")` drops the entry, and `tally["pear"] = 1` adds the key again at the
  end.
- The second `for` gives each key with its value, in the order of the entries. The text
  `"{k} = {v}"` puts both in the line, which makes the last three lines: `fig`, `plum`, then
  `pear`. `for k in tally` alone would visit the same keys without the values.

## Copying and sharing

```assay
let base = ["a": 1, "b": 2]
let alias = base
let dup = base.copy()
alias["a"] = 10
dup["b"] = 20
print(base, dup)
print(base == alias, base == dup)
let merged = dup.merge(["c": 3, "a": 0])
print(merged)
print(dup)
print(base.clear())
print(len(alias))
```

```output
["a": 10, "b": 2] ["a": 1, "b": 20]
true false
["a": 0, "b": 20, "c": 3]
["a": 0, "b": 20, "c": 3]
[:]
0
```

- `let alias = base` names the same map a second time. `base.copy()` makes a new map with the
  same entries, which `dup` holds.
- `alias["a"] = 10` changes the map that `base` also names. `dup["b"] = 20` changes only the
  copy. `print(base, dup)` prints both results on the first line.
- `print(base == alias, base == dup)` prints `true false`. Two maps are equal when they hold
  equal values under the same keys, and `base` and `dup` now differ.
- `dup.merge(...)` adds `"c"` and replaces `"a"` with `0`. Existing keys keep their place and
  the new key goes last. The call changes `dup` and returns it, so `print(merged)` and
  `print(dup)` print the same map on the next two lines.
- `base.clear()` empties the map and returns it, which prints `[:]`. `alias` names the same
  map, so `len(alias)` prints `0`.
