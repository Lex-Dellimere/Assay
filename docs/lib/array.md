# array

An array holds values in order. Indexes are whole numbers from 0. `[]` is the empty array,
`#a` is the count, `a[i]` reads and `a[i] = v` writes an item that exists, and `for (x in a)`
or `for (i, x in a)` visits the items.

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

## Methods that return a value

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

`import "array"` gives the object that holds these methods, and one function more:

- `array.fill(n, v)` returns an array of `n` copies of `v`.

## Example

```lepton
def array = import "array";

def numbers = fun (xs: array) -> xs.all(fun (x) -> type(x) == "number");

def total = fun (xs: numbers): num -> xs.fold(fun (sum, x) -> sum + x, 0);

check total([1, 2, 3]) == 6;

def prices = [4.5, 12, 3, 8];
def cheap = prices.filter(fun (p) -> p < 5).sort();
printf("? of ? cost less than 5: ?\n", #cheap, #prices, cheap.join(" and "));
printf("the total is ?\n", total(prices));
printf("?\n", array.fill(3, 0).push(1).reverse());
```
