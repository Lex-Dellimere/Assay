# array

An array holds values in order. Indexes are whole numbers from 0. `[]` is the empty array,
`len(a)` is the count, `a[i]` reads and `a[i] = v` writes an item that exists, and
`for x in a` or `for i, x in a` visits the items.

## Methods that change the array

- `a.push(v, ...)` adds each argument at the end and returns the array.
- `a.pop()` removes and returns the last item, or `nil` when the array is empty.
- `a.insert(i, v)` puts `v` before index `i`. `i` runs from 0 to the count.
- `a.remove(i)` removes and returns item `i`.
- `a.reverse()` turns the order around and returns the array.
- `a.clear()` removes every item and returns the array.
- `a.sort(less)` sorts in place and returns the array. With no argument it sorts numbers, or
  strings by bytes. `less(x, y)` gives `true` when `x` goes before `y`. Items that compare
  equal keep their order.

## Methods that leave the array as it is

- `a.slice(from, to)` returns a copy of the items from `from` up to `to`, with the index rules
  of [`s.slice`](string.md).
- `a.concat(other)` returns a new array with the items of both.
- `a.find(v, from)` returns the index of the first item equal to `v` at or after `from`, or `nil`.
- `a.has(v)` is `true` when an item equals `v`.
- `a.join(sep)` returns the text of the items with `sep` between them. `sep` is `""` when left out.
- `a.map(f)` returns the array of `f(x)` for each item.
- `a.filter(f)` returns the items for which `f(x)` is `true`.
- `a.fold(f, start)` returns `f(f(f(start, a[0]), a[1]), ...)`.
- `a.each(f)` calls `f(x)` for each item and returns the array.
- `a.any(f)` is `true` when `f(x)` is `true` for some item, and `a.all(f)` when it is for each.

`use array` gives these methods as functions, and one function more:

- `array.fill(n, v)` returns an array of `n` copies of `v`. `v` is `nil` when left out.

## Adding and removing

`push`, `pop`, `insert`, `remove`, `reverse` and `clear` change the array they are called on.

```assay
let queue = []
queue.push("ink", "pen")
queue.insert(1, "cap")
print(queue)
print(queue.pop())
print(queue.remove(0))
print(queue)
print([].pop())
queue.push("lid", "nib")
print(queue.reverse())
print(queue)
print(queue.clear())
print(len(queue))
```

```output
["ink", "cap", "pen"]
pen
ink
["cap"]
nil
["nib", "lid", "cap"]
["nib", "lid", "cap"]
[]
0
```

- Line 1 makes an empty array. Line 2 adds two items, so `queue` holds `ink` and `pen`.
- Line 3 puts `cap` before index 1. Line 4 prints the first output line, `["ink", "cap", "pen"]`.
- Line 5 removes the last item and prints it, which is the second output line, `pen`.
- Line 6 removes the item at index 0 and prints it, which is the third output line, `ink`.
- Line 7 prints the fourth output line, `["cap"]`, the one item left.
- Line 8 calls `pop` on an empty array and prints `nil`, the fifth output line.
- Line 9 adds `lid` and `nib`, so `queue` holds `cap`, `lid` and `nib`.
- Line 10 reverses the array in place and returns it. It prints the sixth output line.
- Line 11 prints `queue` again and shows the same reversed order, which is the seventh output
  line. The reverse changed the array itself.
- Line 12 empties the array and returns it, which is the eighth output line, `[]`.
- Line 13 prints the count, `0`, the last output line.

`remove` and `insert` fault when the index is outside the array.

```text
remove.as:2:13: error: array.remove: index 5 is out of range
   │
 2 │ queue.remove(5)
   │             ^
  in top level (remove.as:2)
```

```text
insert.as:2:13: error: array.insert: needs an index from 0 to 2 and a value
   │
 2 │ queue.insert(3, "cap")
   │             ^
  in top level (insert.as:2)
```

The first fault comes from `queue.remove(5)` on an array of two items. The second comes from
`queue.insert(3, "cap")` on the same array, where the index can be 0, 1 or 2.

## Map, filter and fold

`map`, `filter` and `fold` give a new value and leave the array they are called on as it was.
`any`, `all` and `each` also leave it as it was.

```assay
let prices = [4.5, 12, 3, 8]
let doubled = prices.map(fn (p) { p * 2 })
let cheap = prices.filter(fn (p) { p < 5 })
let total = prices.fold(fn (sum, p) { sum + p }, 0)
print(doubled)
print(cheap)
print(total)
print(prices)
print(prices.any(fn (p) { p > 10 }))
print(prices.all(fn (p) { p > 3 }))
prices.each(fn (p) { print("price {p}") })
```

```output
[9, 24, 6, 16]
[4.5, 3]
27.5
[4.5, 12, 3, 8]
true
false
price 4.5
price 12
price 3
price 8
```

- Line 1 makes the array of four prices.
- Line 2 calls the function on each price and collects the results in a new array, `doubled`.
- Line 3 keeps the prices below 5 in a new array, `cheap`.
- Line 4 starts with `sum` at 0 and adds each price, so `total` is 27.5.
- Lines 5 to 7 print `doubled`, `cheap` and `total`, which are the first three output lines.
- Line 8 prints `prices`, the fourth output line. It still holds all four original prices.
- Line 9 prints `true` because 12 is above 10. Line 10 prints `false` because 3 is not above 3.
  These are the fifth and sixth output lines.
- Line 11 calls the function on each price and prints one line for it, which makes the last four
  output lines.

## Sorting

`sort` changes the array and returns it. Copy the array first with `slice` when the original order
is needed.

```assay
let numbers = [10, 9, 100, 1]
let words = ["pear", "fig", "banana", "kiwi"]
print(numbers.sort())
print(numbers)
let sorted = words.slice(0, len(words)).sort()
print(sorted)
print(words)
words.sort(fn (x, y) { len(x) < len(y) })
print(words)
words.sort(fn (x, y) { len(x) > len(y) })
print(words)
```

```output
[1, 9, 10, 100]
[1, 9, 10, 100]
["banana", "fig", "kiwi", "pear"]
["pear", "fig", "banana", "kiwi"]
["fig", "pear", "kiwi", "banana"]
["banana", "pear", "kiwi", "fig"]
```

- Lines 1 and 2 make an array of numbers and an array of words.
- Line 3 sorts the numbers by value, so 100 comes last. It prints the first output line.
- Line 4 prints `numbers` and shows the same sorted order, the second output line. The sort
  changed the array.
- Line 5 copies all of `words` with `slice`, then sorts the copy by bytes. Line 6 prints it,
  which is the third output line.
- Line 7 prints `words`, the fourth output line. It keeps its first order because only the copy
  was sorted.
- Line 8 sorts `words` itself with a function. The function answers `true` when `x` is shorter
  than `y`. Line 9 prints the fifth output line. `pear` and `kiwi` have the same length and keep
  the order they had.
- Line 10 sorts `words` again with the opposite test. Line 11 prints the last output line, with
  the longest word first.

A sort with no function faults when the items cannot be compared.

```text
array:40:29: error: array._sort: cannot order string with number
    │
 40 │         less == nil -> _sort(items)
    │                             ^
  in sort (array:40)
  in the test of sort.array (array:38)
  in top level (sort.as:2)
```

The program behind it is `let mixed = [3, "two", 1]` on line 1 and `mixed.sort()` on line 2.

## Slicing and searching

`slice` and `concat` give a new array. `find`, `has` and `join` read the array. `array.fill` is
the one function that has no method form, so it needs `use array`.

```assay
use array
let letters = ["a", "b", "c", "d", "b"]
print(letters.slice(1, 3))
print(letters.concat(["e"]))
print(letters.find("b"))
print(letters.find("b", 2))
print(letters.find("z"))
print(letters.has("d"))
print(letters.join("-"))
print(letters.join())
print(letters)
print(array.fill(3, 0))
```

```output
["b", "c"]
["a", "b", "c", "d", "b", "e"]
1
4
nil
true
a-b-c-d-b
abcdb
["a", "b", "c", "d", "b"]
[0, 0, 0]
```

- Line 1 lets the program call `array.fill`. Line 2 makes the array of five letters.
- Line 3 copies the items from index 1 up to, but not including, index 3. It prints the first
  output line, `["b", "c"]`.
- Line 4 builds a new array of the letters plus `e`, which is the second output line.
- Line 5 prints 1, the index of the first `b`. Line 6 starts the search at index 2 and prints 4,
  the index of the second `b`. Line 7 finds no `z` and prints `nil`. These are the third,
  fourth and fifth output lines.
- Line 8 prints `true` because `d` is in the array, the sixth output line.
- Line 9 joins the items with `-`, the seventh output line. Line 10 joins them with no
  separator, the eighth output line.
- Line 11 prints `letters`, the ninth output line. `slice`, `concat` and `join` left it as it was.
- Line 12 makes an array of three zeros, the last output line.
