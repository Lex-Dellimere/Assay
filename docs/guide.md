# Guide

This page walks through the language one topic at a time. Each example is a complete program
with the output it prints, followed by a line by line account of how the code makes that
output. The [reference](reference.md) holds every rule in full.

## Build and run

Assay builds with the [Mettle](https://github.com/The-Mettle-Project/Mettle) compiler and its
`mbuild` tool.

```bash
mbuild build -r
build/linux/release/assay hello.as
```

The binary is one static file. Copy it anywhere on your path and call it `assay`.

```assay
print("hello")
```

```output
hello
```

- `print("hello")` is the only line. It calls `print` with one string.
- `print` writes the text and a line break, which makes the output line `hello`.

A program is a file that ends in `.as`. A statement ends with its line, and `#` starts a
comment that runs to the end of the line.

## Names

`let` names a value for good. `var` names a value that an assignment can change.

```assay
let limit = 10
var count = 0
count += 1
count += 1
print("{count} of {limit}")
```

```output
2 of 10
```

- Line 1 defines `limit` as 10. It can never hold another value.
- Line 2 defines `count` as 0.
- Lines 3 and 4 each add 1 to `count`, so it holds 2.
- Line 5 puts the value of `count` and of `limit` into a string, and prints it as the output
  line `2 of 10`. The text between `{` and `}` is any expression.

`static` makes a value once while the program loads, and `lazy` makes it at its first read.
Neither may touch a `var` or the world outside the program, so the time at which the value is
made changes nothing.

```assay
fn square(n: int) -> int { n * n }

static squares = [1, 2, 3].map(fn (n) { square(n) })
lazy total = squares.fold(fn (a, b) { a + b }, 0)

print(squares)
print(total)
```

```output
[1, 4, 9]
14
```

- Line 1 defines the function `square`.
- Line 3 defines `squares` as a `static`. The loader makes it before line 6 runs, by calling
  `square` on 1, 2 and 3.
- Line 4 defines `total` as a `lazy`. Nothing is added yet. The loader checks it once, and the
  run makes it again at its first read.
- Line 6 prints `squares`, which makes the output line `[1, 4, 9]`.
- Line 7 reads `total` for the first time. The fold adds the three squares and keeps the sum,
  which makes the output line `14`.

A `static` that reaches a `var` is a load error, and the message names the path to it.

```text
var count = 0

fn bump() -> int {
    count += 1
    return count
}

static first = bump()
print(first)
```

```text
bump.as:8:8: error: the static first reads the var count through bump, and a static touches nothing
   │
 1 │ var count = 0
   │     ----- count is a var
   ┆
 8 │ static first = bump()
   │        ^^^^^
```

The `static` on line 8 calls `bump`, and `bump` reads and writes the `var` count. The error
sits at the name of the `static` and a label marks the `var`. A `static` that calls a function
with no such effect loads.

```assay
fn start() -> int { 10 }

static first = start()
print(first)
```

```output
10
```

- Line 1 defines `start`, which gives 10 and touches nothing.
- Line 3 makes `first` from it while the program loads.
- Line 4 prints it, which makes the output line `10`.

No name can be defined where the same name is already visible, in any block or function of the
file. A parameter is a name too.

```text
let size = 3

fn double(n: int) -> int {
    let size = n * 2
    return size
}

print(double(size))
```

```text
again.as:4:9: error: 'size' is already defined on line 1
   │
 1 │ let size = 3
   │     ---- first defined here
   ┆
 4 │     let size = n * 2
   │         ^^^^
```

The `let size` on line 4 sits inside `double`, where the `size` of line 1 is visible. The
message names the line of the first definition and a label marks it. Picking a fresh name
fixes it.

```assay
let size = 3

fn double(n: int) -> int {
    let twice = n * 2
    return twice
}

print(double(size))
```

```output
6
```

- Line 1 defines `size` as 3.
- Lines 3 to 6 define `double`, which holds `n * 2` in the fresh name `twice` and returns it.
- Line 8 calls `double(size)`, which gives 6 and makes the output line `6`.

A name defined inside a function has to be read somewhere, and a `var` has to be assigned
again somewhere. Both are errors before the program starts.

```text
fn show(n: int) -> int {
    let held = n * 2
    var seen = n
    return n
}

print(show(2))
```

```text
unused.as:2:9: error: 'held' is never used
   │
 2 │     let held = n * 2
   │         ^^^^
unused.as:3:9: error: 'seen' is never used
   │
 3 │     var seen = n
   │         ^^^^
```

`held` and `seen` are defined and never read. A `var` that is read but never assigned again has
its own message.

```text
fn show(n: int) -> int {
    var seen = n
    return seen
}

print(show(2))
```

```text
varlet.as:2:9: error: 'seen' never changes, use let
   │
 2 │     var seen = n
   │         ^^^^
```

Each error has the fix its message gives. A name that is read stays, and a `var` that never
changes becomes a `let`.

```assay
fn show(n: int) -> int {
    let doubled = n * 2
    var seen = n
    seen += doubled
    return seen
}

print(show(2))
```

```output
6
```

- Line 2 defines `doubled` as `n * 2`.
- Line 3 defines `seen` as a `var` that starts at `n`.
- Line 4 adds `doubled` to `seen`. This reads `doubled` and assigns `seen`, so both rules hold.
- Line 5 returns `seen`. For `show(2)` that is 2 plus 4, which makes the output line `6`.

```assay
fn show(n: int) -> int {
    let seen = n
    return seen
}

print(show(2))
```

```output
2
```

- Line 2 defines `seen` as a `let`.
- Line 3 returns it. For `show(2)` that is 2, which makes the output line `2`.

## Values

Assay has `nil`, `true` and `false`.

```assay
let nothing = nil
let ready = true
print(nothing, ready, not ready)
print(nothing == nil, 3 > 2 and 2 > 3)
```

```output
nil true false
true false
```

- Line 1 defines `nothing` as `nil` and line 2 defines `ready` as `true`.
- Line 3 prints `nil`, `true` and `false`. The last is `not ready`, which makes the output line
  `nil true false`.
- Line 4 prints two comparisons. `nothing == nil` is `true`, and `3 > 2 and 2 > 3` is `false`,
  which makes the output line `true false`.

Numbers such as `42` and `3.5` are 64 bit floats while a program runs. A whole number is exact
up to 9007199254740992. A type such as `u8` or `i16` says the range a value must keep and the
bits it takes in a layout, and the value itself is still a float.

```assay
print(7 / 2, 7 % 3, 1e3, 0x2A)
print(0.1 + 0.2)
print(9007199254740992 + 1)
print(1 / 0)
```

```output
3.5 1 1000 42
0.30000000000000004
9007199254740992
inf
```

- Line 1 prints four numbers: `7 / 2` is the quotient 3.5, `7 % 3` is the remainder 1, `1e3` is
  1000 and `0x2A` is 42. That is the output line `3.5 1 1000 42`.
- Line 2 adds two fractions that a float holds with a tiny error, which makes the output line
  `0.30000000000000004`.
- Line 3 adds 1 to 9007199254740992. The sum is past the exact range, so the result stays
  9007199254740992.
- Line 4 divides by zero, which gives infinity and makes the output line `inf`.

Strings are bytes that never change. `{expression}` puts a value in the text, and `\{` is a
literal brace.

```assay
let name = "ann"
let cafe = "caf\xc3\xa9"
print("hello {name}, {len(name)} letters, {1 + 2}")
print("a brace: \{ok}")
print(len(cafe), "ab" + "cd", "ab" < "b", name.upper())
```

```output
hello ann, 3 letters, 3
a brace: {ok}
5 abcd true ANN
```

- Line 1 defines `name` and line 2 defines `cafe` with the escapes `\xc3\xa9`, which are the two
  bytes of an accented letter.
- Line 3 puts `name`, the length of `name` and the sum `1 + 2` into the text. That makes the
  output line `hello ann, 3 letters, 3`.
- Line 4 writes `\{ok}`, which prints a brace and the text after it, so the output line is
  `a brace: {ok}`.
- Line 5 prints the length of `cafe`, which is 5 bytes, then the join `"ab" + "cd"`, then
  `"ab" < "b"`, which compares bytes and gives `true`, then `name.upper()`. That makes the
  output line `5 abcd true ANN`.

An array holds items in order.

```assay
let xs = [10, 20, 30]
xs.push(40)
xs[0] = 5
print(xs, len(xs), xs[3])
print([1, 2] == [1, 2], [1, 2] == [2, 1])
```

```output
[5, 20, 30, 40] 4 40
true false
```

- Line 1 defines `xs` with three items.
- Line 2 pushes 40 to the end, so `xs` holds four items.
- Line 3 replaces the item at index 0 with 5.
- Line 4 prints the array, its length and the item at index 3, which makes the output line
  `[5, 20, 30, 40] 4 40`.
- Line 5 compares two arrays by what they hold. `[1, 2] == [1, 2]` is `true` and `[1, 2] ==
  [2, 1]` is `false`, which makes the output line `true false`.

An index past the end of an array is a fault.

```text
let xs = [1, 2, 3]
print(xs[3])
```

```text
outofrange.as:2:9: error: index 3 is out of range (0 to 2)
   │
 2 │ print(xs[3])
   │         ^
  in top level (outofrange.as:2)
```

The array has indexes 0 to 2, and line 2 reads index 3. The check on `len` keeps the read from
happening.

```assay
let xs = [1, 2, 3]
print(xs[2])
print(len(xs) > 3 and xs[3] > 0)
```

```output
3
false
```

- Line 2 prints `xs[2]`, which is 3, as the first output line.
- Line 3 tests `len(xs) > 3` first. That is `false`, and `and` skips its right side, so `xs[3]`
  is never read. The output line is `false`.

A map holds values under keys. The empty map is `[:]`.

```assay
let prices = ["tea": 4, "rice": 12]
prices["salt"] = 2
print(prices["tea"], prices["pepper"], prices["pepper"] ?? 0)
print(len(prices), prices.keys(), prices == ["tea": 4, "rice": 12, "salt": 2])
let empty = [:]
print(len(empty))
```

```output
4 nil 0
3 ["tea", "rice", "salt"] true
0
```

- Line 1 defines a map with two keys and line 2 adds the key `"salt"`.
- Line 3 prints three reads. `prices["tea"]` is 4. `prices["pepper"]` is `nil`, since a map
  gives `nil` for a key it lacks. `prices["pepper"] ?? 0` is 0, since `a ?? b` is `b` when `a`
  is `nil`. That makes the output line `4 nil 0`.
- Line 4 prints the number of keys, the keys in the order they were added, and a comparison with
  a map that holds the same values under the same keys, which is `true`. That makes the output
  line `3 ["tea", "rice", "salt"] true`.
- Lines 5 and 6 define an empty map and print its length, which makes the output line `0`.

## Functions

A function with a name at the top level gives a type to each parameter and to its result.
A parameter written `name = value` may be left out by the caller.

```assay
fn area(w: num, h: num) -> num { w * h }

fn greet(name: str, mark: str = "!") -> str { "hello {name}{mark}" }

print(area(3, 4))
print(greet("ann"))
print(greet("bob", "?"))
```

```output
12
hello ann!
hello bob?
```

- Line 1 defines `area` with two `num` parameters and a `num` result. Its value is the last
  expression of the body, `w * h`.
- Line 3 defines `greet` with a default for `mark`.
- Line 5 prints `area(3, 4)`, which makes the output line `12`.
- Line 6 calls `greet("ann")`. The caller leaves out `mark`, so it takes the default `"!"`, and
  the output line is `hello ann!`.
- Line 7 calls `greet("bob", "?")`, which makes the output line `hello bob?`.

`return value` leaves a function early. The last expression of the body gives the value when
no `return` ran.

```assay
fn describe(n: int) -> str {
    when {
        n < 0 -> { return "negative" }
    }
    "zero or more"
}

print(describe(-5))
print(describe(5))
```

```output
negative
zero or more
```

- Line 3 returns `"negative"` when `n < 0`, and the call ends there.
- Line 5 is the last expression, so it is the value for every other call.
- `describe(-5)` takes the early return and makes the output line `negative`.
- `describe(5)` skips the `when` arm and gives `"zero or more"`, which makes the output line
  `zero or more`.

A function can keep a variable alive after the function that made it has returned. This
counter is made by a closure.

```assay
fn counter() -> fn {
    var n = 0
    return fn () { n += 1; return n }
}

let first = counter()
let second = counter()
print(first(), first(), first())
print(second())
```

```output
1 2 3
1
```

- Line 1 defines `counter`, whose result type is `fn`.
- Line 2 defines `n` as 0 inside the call. Line 3 returns a function that adds 1 to `n` and
  returns it.
- Line 6 calls `counter()` and names the new function `first`. Line 7 does the same for
  `second`. Each call has its own `n`.
- Line 8 calls `first` three times. The first call makes `n` 1, the second 2 and the third 3,
  which makes the output line `1 2 3`.
- Line 9 calls `second` once. Its `n` is still 0, so it gives 1 and makes the output line `1`.

A function without a name is a value you can pass. It may leave its types out.

```assay
let double = fn (x) { x * 2 }
print([1, 2, 3].map(double))
print([1, 2, 3].map(fn (x) { x + 10 }))
```

```output
[2, 4, 6]
[11, 12, 13]
```

- Line 1 names a function `double` with `let`.
- Line 2 maps it over the array. `map` calls it once for each item, which makes the output line
  `[2, 4, 6]`.
- Line 3 passes a function written in place. It adds 10 to each item, which makes the output
  line `[11, 12, 13]`.

A function with a name at the top level that has no types is an error before the program
starts.

```text
fn area(w, h) { w * h }

print(area(3, 4))
```

```text
untyped.as:1:9: error: the function 'area' needs a type for its parameter 'w', which may be any
   │
 1 │ fn area(w, h) { w * h }
   │         ^
untyped.as:1:12: error: the function 'area' needs a type for its parameter 'h', which may be any
   │
 1 │ fn area(w, h) { w * h }
   │            ^
untyped.as:1:4: error: the function 'area' needs a result type, which may be nil or any
   │
 1 │ fn area(w, h) { w * h }
   │    ^
```

Each parameter and the result needs a type. `any` lets every value through.

```assay
fn area(w: num, h: num) -> num { w * h }

print(area(3, 4))
```

```output
12
```

- Line 1 gives `w` and `h` the type `num` and the result the type `num`.
- Line 3 prints `area(3, 4)`, which makes the output line `12`.

A call must pass as many arguments as the function has parameters, less those with a default.

```text
fn area(w: num, h: num) -> num { w * h }
print(area(3))
```

```text
arity.as:2:11: error: area takes 2 arguments but got 1
   │
 2 │ print(area(3))
   │           ^
```

The call on line 2 passes 1 argument and `area` takes 2.

```assay
fn area(w: num, h: num) -> num { w * h }

print(area(3, 4))
```

```output
12
```

## Choosing and repeating

`when` gives the value of the first arm whose test is `true`.

```assay
fn sign(n: num) -> str {
    when {
        n > 0 -> "positive"
        n < 0 -> "negative"
        else -> "zero"
    }
}

for n in [3, -1, 0] { print(n, "is", sign(n)) }
```

```output
3 is positive
-1 is negative
0 is zero
```

- Lines 1 to 7 define `sign`. The `when` tests `n > 0`, then `n < 0`, and the `else` arm
  answers for everything else.
- Line 9 loops over the array `[3, -1, 0]` and prints the number, the word `is` and the result
  of `sign`.
- 3 takes the first arm, which makes the output line `3 is positive`.
- -1 passes the first test and fails the second, which makes the output line `-1 is negative`.
- 0 fails both tests and takes `else`, which makes the output line `0 is zero`.

`for x in xs` visits an array, the bytes of a string or the keys of a map. `for i in a..b`
counts from `a` up to `b` and stops before it.

```assay
var total = 0
for i in 0..5 { total += i }
print(total)

for ch in "abc" { print(ch) }

let ages = ["ann": 31, "bob": 27]
for name in ages { print(name, ages[name]) }
for name, age in ages { print(name, age) }
for i, x in ["a", "b"] { print(i, x) }
```

```output
10
97
98
99
ann 31
bob 27
ann 31
bob 27
0 a
1 b
```

- Lines 1 to 3 count with `0..5`, so `i` takes 0, 1, 2, 3 and 4. The sum 10 is the first output
  line.
- Line 5 visits the bytes of `"abc"`, which are the numbers 97, 98 and 99, one output line each.
- Line 7 defines a map, and line 8 visits its keys. It prints each name with its age, which
  makes `ann 31` and `bob 27`.
- Line 9 uses `for name, age in ages`, which also gives the value of each key. It prints the same
  two lines again.
- Line 10 uses `for i, x in` over an array, which gives the index and the item, and makes `0 a`
  and `1 b`.

`for test { }` repeats while the test holds, and `for { }` repeats until a `break`.

```assay
var n = 20
for n > 3 { n -= 3 }
print(n)

var tries = 0
let found = for {
    tries += 1
    when { tries * tries > 50 -> break tries }
}
print(found)
```

```output
2
8
```

- Line 1 defines `n` as 20. Line 2 takes 3 from it while `n > 3` holds. It runs for 20, 17, 14,
  11, 8 and 5, and stops at 2, which makes the output line `2`.
- Line 5 defines `tries` and line 6 defines `found` as the value of a `for { }` loop.
- Each pass adds 1 to `tries`. The `when` breaks with the value of `tries` once `tries * tries`
  passes 50. That first happens at 8, since 7 times 7 is 49 and 8 times 8 is 64. The output line is
  `8`.

A test must be `true` or `false`. A number or `nil` in its place is an error.

```text
let n = 1
print(when { n -> "yes", else -> "no" })
```

```text
nottest.as:2:7: error: a condition must be true or false, not 1
   │
 2 │ print(when { n -> "yes", else -> "no" })
   │       ^
```

The arm on line 2 tests `n`, which holds 1. A comparison gives a boolean.

```assay
let n = 1
print(when { n > 0 -> "yes", else -> "no" })
```

```output
yes
```

- Line 1 defines `n` as 1.
- Line 2 tests `n > 0`, which is `true`, so the `when` gives `"yes"`. That is the output line
  `yes`.

## Types

A type after a parameter says what the function accepts, and a type after `->` says what it gives
back. The kinds are `num`, `int`, `str`, `bool`, `array`, `map`, `fn`, `record` and `any`.
`str?` also lets `nil` through. `[num]` is an array whose items are all numbers, and
`[str: int]` is a map with string keys and whole number values.

```assay
fn half(n: num) -> num { n / 2 }
fn shout(text: str?) -> str { when { text == nil -> "", else -> text.upper() } }
fn longest(words: [str]) -> int {
    var best = 0
    for w in words { when { len(w) > best -> { best = len(w) } } }
    return best
}
fn total(prices: [str: int]) -> int {
    var sum = 0
    for name in prices { sum += prices[name] }
    return sum
}

print(half(5), "[{shout(nil)}]", shout("hi"))
print(longest(["a", "abc"]), total(["tea": 4, "rice": 12]))
```

```output
2.5 [] HI
3 16
```

- `half` takes a `num` and gives a `num`. `half(5)` is 2.5.
- `shout` takes `str?`, so it accepts `nil`. With `nil` it gives the empty string, and the
  program prints it between brackets as `[]`. With `"hi"` it gives `HI`. Together with
  `half(5)` that is the output line `2.5 [] HI`.
- `longest` takes `[str]`, an array of strings. It gives the length of the longest, 3 for
  `["a", "abc"]`.
- `total` takes `[str: int]`, a map from strings to whole numbers. It adds the values, which is
  16. With `longest` that makes the output line `3 16`.

A call with an argument of the wrong type is an error at the argument.

```text
fn half(n: num) -> num { n / 2 }

print(half("ten"))
```

```text
badarg.as:3:12: error: 'n' of half must be num, not "ten"
   │
 1 │ fn half(n: num) -> num { n / 2 }
   │         ------ half takes num here
   ┆
 3 │ print(half("ten"))
   │            ^^^^^
```

`half` takes a `num` and line 3 passes a string. The loader finds this, since both are known,
and a label marks the type that the parameter asks for.

```assay
fn half(n: num) -> num { n / 2 }

print(half(10))
```

```output
5
```

- Line 3 passes 10, which makes the output line `5`.

The type of every item of an array or map is tested when it passes a parameter.

```text
fn total(items: [str: int]) -> int {
    var sum = 0
    for name in items { sum += items[name] }
    return sum
}

let prices = ["tea": 4, "rice": "twelve"]
print(total(prices))
```

```text
badmap.as:8:12: error: 'items' of total must be [str: int], not ["tea": 4, "rice": "twelve"]
   │
 8 │ print(total(prices))
   │            ^
  in top level (badmap.as:8)
```

The map on line 7 holds the string `"twelve"` under `"rice"`, so it is no `[str: int]`. The
message shows the whole value.

```assay
fn total(items: [str: int]) -> int {
    var sum = 0
    for name in items { sum += items[name] }
    return sum
}

let prices = ["tea": 4, "rice": 12]
print(total(prices))
```

```output
16
```

- Line 7 holds numbers under both keys.
- Line 8 calls `total`, which adds 4 and 12 and makes the output line `16`.

`type name = T where test` gives a name to a type with a condition on it. The test names the
value `it`.

```assay
type nat = int where it >= 0
type name = str where len(it) > 0

fn pick(n: nat, label: name) -> str { "{label}{n}" }

print(pick(3, "item"))
```

```output
item3
```

- Line 1 defines `nat`, a whole number that is 0 or more.
- Line 2 defines `name`, a string with at least one byte.
- Line 4 defines `pick`, which takes a `nat` and a `name` and joins them.
- Line 6 passes 3 and `"item"`, which pass both tests and make the output line `item3`.

A value that fails the test of its type is an error at the argument.

```text
type nat = int where it >= 0

fn pick(n: nat) -> str { "item{n}" }

print(pick(-1))
```

```text
nat_bad.as:5:11: error: 'n' of pick must be nat, not -1
   │
 5 │ print(pick(-1))
   │           ^
  in top level (nat_bad.as:5)
```

Line 5 passes -1, which is no `nat`.

A choice names the alternatives of a type. Each alternative is a constant that holds its own
name, so `locked` prints as `locked`. `when s, e { }` reads two subjects, and each arm gives a
pattern for each. When the subjects are choices or booleans and the arms have no `else`, the
arms must answer every combination.

```text
type state = locked | unlocked
type event = coin | push

fn step(s: state, e: event) -> state {
    when s, e {
        locked, coin -> unlocked
        any, push -> locked
    }
}

print(step(locked, coin))
```

```text
turnstile_short.as:5:5: error: step does not answer unlocked, coin
   │
 5 │     when s, e {
   │     ^^^^^^^^^
```

The arms answer `locked, coin` and every `push`, but `unlocked, coin` is left out. The loader
names the combination.

```assay
type state = locked | unlocked
type event = coin | push

fn step(s: state, e: event) -> state {
    when s, e {
        locked, coin -> unlocked
        unlocked, coin -> unlocked
        any, push -> locked
    }
}

print(locked, step(locked, coin), step(unlocked, push))
```

```output
locked unlocked locked
```

- Lines 1 and 2 define the choices `state` and `event`.
- Line 4 defines `step`, which takes both and gives a `state`.
- Line 6 answers `locked, coin` with `unlocked`, and line 7 answers `unlocked, coin` with
  `unlocked`. Line 8 uses `any` for the state, so every state with `push` gives `locked`.
  Together the arms answer all four combinations.
- Line 12 prints `locked`, which prints as its own name, then `step(locked, coin)`, which is
  `unlocked`, then `step(unlocked, push)`, which is `locked`. That makes the output line
  `locked unlocked locked`.

`where` after the result type is a test on the parameters, and `gives r:` names the result and
tests it.

```assay
fn clamp(x: num, lo: num, hi: num) -> num
    where lo <= hi
    gives r: lo <= r and r <= hi
{
    when { x < lo -> lo, x > hi -> hi, else -> x }
}

print(clamp(15, 0, 10), clamp(-4, 0, 10), clamp(7, 0, 10))
```

```output
10 0 7
```

- Line 2 says the call needs `lo <= hi`.
- Line 3 says the result `r` must lie between `lo` and `hi`.
- Line 5 holds the body. It gives `lo` below the range, `hi` above it and `x` inside it.
- Line 8 prints three calls: 15 is above the range and gives 10, -4 is below it and gives 0,
  and 7 is inside and gives 7. That makes the output line `10 0 7`.

A call that breaks the `where` is an error at the test in the function.

```text
fn clamp(x: num, lo: num, hi: num) -> num
    where lo <= hi
{
    when { x < lo -> lo, x > hi -> hi, else -> x }
}

let top = 5
print(clamp(1, 8, top))
```

```text
clamp_where.as:2:11: error: clamp needs lo <= hi
   │
 2 │     where lo <= hi
   │           │  │  │
   │           │  │  5
   │           │  false
   │           8
   ┆
 8 │ print(clamp(1, 8, top))
   │       ----- called here
  in clamp (clamp_where.as:2)
  in top level (clamp_where.as:8)
```

Line 8 passes `lo` as 8 and `hi` as 5, so `lo <= hi` is `false`. The values under the test give
each part of it, and the label `called here` marks the call.

A result that breaks the `gives` is an error at the start of its test.

```text
fn clamp(x: num, lo: num, hi: num) -> num
    gives r: lo <= r and r <= hi
{
    when { x < lo -> lo + 1, x > hi -> hi, else -> x }
}

print(clamp(15, 0, 10))
```

```text
clamp_gives.as:2:14: error: the result of clamp breaks lo <= r and r <= hi
   │
 1 │ fn clamp(x: num, lo: num, hi: num) -> num
   │    ----- the check pass called clamp(-1, 0, 0)
 2 │     gives r: lo <= r and r <= hi
   │              │  │  │ │   │ │  │
   │              │  │  │ │   │ │  0
   │              │  │  │ │   │ false
   │              │  │  │ │   1
   │              │  │  │ false
   │              │  │  1
   │              │  true
   │              0
  in clamp (clamp_gives.as:2)
```

The arm for a small `x` gives `lo + 1`, which is above `hi` when `lo` equals `hi`. The check
pass tries `clamp(-1, 0, 0)`, and the label on the name `clamp` shows that call. The values
under the test give each part of it.

## What happens before the program runs

```mermaid
flowchart LR
  load["load<br/>syntax, names, types, cases"]
  check["check<br/>each function on small values,<br/>each check"]
  load ==> check ==> run["run"]
  load -. error .-> stop["the program does not start"]
  check -. error .-> stop
```

The loader calls every function whose parameters all have types, with small values of those
types. The small values of `int` are 0, 1, -1, 2, 3 and 10, the small values of `str` are `""`,
`"a"`, `"ab"`, `" "` and `"Zz9"`, and the small values of `array` are `[]`, `[0]`, `[2, 1]`,
`["a"]` and `["b", "a"]`. Each number and string that the function writes in its body joins
them, so that a branch for `n == 4041` is tried with 4040, 4041 and 4042. A call that ends in a
fault stops the program from starting, and the error shows the call. A call that breaks the
`where` of the function is left out.

This program is wrong for the empty array.

```text
fn half(xs: array) -> num { xs[0] / 2 }

print(half([8, 2]))
```

```text
half.as:1:31: error: index 0 is out of range (it is empty)
   │
 1 │ fn half(xs: array) -> num { xs[0] / 2 }
   │                               ^
   │
    the check pass called half([]) before the program started
  in half (half.as:1)
```

- The error sits at `xs[0]` on line 1, where the array is empty.
- The note under the excerpt says the check pass called `half([])` before the program started.
- The last line gives the function that was running.

The program never printed 4. A type says what the function needs.

```assay
type filled = [num] where len(it) > 0

fn half(xs: filled) -> num { xs[0] / 2 }

print(half([8, 2]))
```

```output
4
```

- Line 1 defines `filled`, an array of numbers with at least one item.
- Line 3 gives `half` a parameter of that type. The check pass now tries only arrays that pass
  the test.
- Line 5 prints `half([8, 2])`. The first item 8 halves to 4, which makes the output line `4`.

A function with a parameter of type `fn` or `record` is not tried, so its mistakes show
only when that line runs. A parameter of type `any` is tried with `nil`, booleans, numbers, text,
arrays and maps. `assay -c file.as` runs the load and the check and prints what became
of each function.

```text
fn sign(n: int) -> str {
    when {
        n > 0 and n % 7 == 6 and n > 50 -> "odd one"
        n > 0 -> "positive"
        n < 0 -> "negative"
        else -> "zero"
    }
}

fn answer() -> int { 42 }

fn same(f: fn) -> any { f(1) }

print(sign(3), answer(), same(fn (n) { n }))
```

```bash
assay -c coverage.as
```

```text
sign checked with 13 calls
answer not tried, it has no parameters
same not tried, the parameter 'f' is fn
coverage.as:3:9: no call reached this when arm
checked 1 function and 0 checks with 14 calls
```

- `sign checked with 13 calls` says the check pass called `sign` 13 times. The body writes 0, 7,
  6 and 50, and each of them joins the small values with the numbers one below and one above.
  Seven of those are new, which are 5, 6, 7, 8, 49, 50 and 51. With the six small values of
  `int` they make 13 values.
- `answer not tried, it has no parameters` says there was nothing to vary.
- `same not tried, the parameter 'f' is fn` says why `same` was left out.
- `coverage.as:3:9: no call reached this when arm` names the first arm, which needs a number
  above 50 that leaves 6 when divided by 7. None of the small values has both.
- The last line counts the functions, the checks and the calls.

`check` states a fact about the program. `check all` states one for every small value of its
types.

```assay
type nat = int where it >= 0

fn fact(n: nat) -> nat { when { n == 0 -> 1, else -> n * fact(n - 1) } }

check fact(5) == 120
check all n: nat -> fact(n + 1) == (n + 1) * fact(n)

print(fact(10))
```

```output
3628800
```

- Line 1 defines `nat` and line 3 defines `fact` over it. Zero gives 1, and any other number
  multiplies by the factorial of the one before it.
- Line 5 states that `fact(5) == 120`.
- Line 6 states that for every small `nat` `n`, `fact(n + 1)` equals `(n + 1) * fact(n)`.
- Line 8 prints `fact(10)`, which makes the output line `3628800`. The two checks run during
  the check pass and are skipped when the program runs.

With the type `int` in place of `nat`, the loader shows a call that never ends.

```text
fn fact(n: int) -> int { when { n == 0 -> 1, else -> n * fact(n - 1) } }
print(fact(5))
```

```text
fact_int.as:1:62: error: stack overflow
   │
 1 │ fn fact(n: int) -> int { when { n == 0 -> 1, else -> n * fact(n - 1) } }
   │                                                              ^
   │
    the check pass called fact(-1) before the program started
  in fact (fact_int.as:1)
  and 989 more
```

`fact(-1)` calls `fact(-2)` and so on, and the stack runs out. The note names the call, and the
trace ends with the count of calls it leaves out.

## Records and methods

A record type names its fields and their types. A record is made with the name of its type.

```assay
type point = { x: num, y: num }
type user = {
    name: str
    age: int
    nick: str?
}

let p = point { x: 1, y: 2 }
let u = user { name: "ann", age: 30, nick: nil }
p.x = 5
print(p)
print(u.name, u.nick)
print(p == point { x: 5, y: 2 })
```

```output
point { x: 5, y: 2 }
ann nil
true
```

- Line 1 defines `point` with two number fields.
- Lines 2 to 6 define `user` with the fields one to a line. `nick` is `str?`, so it may hold
  `nil`.
- Lines 8 and 9 make a `point` and a `user`.
- Line 10 assigns 5 to the field `x`, and the assignment tests 5 against the type of the field.
- Line 11 prints the record, which makes the output line `point { x: 5, y: 2 }`.
- Line 12 prints a field of each record, which makes the output line `ann nil`.
- Line 13 compares `p` with a new `point`. The two records have the same type and equal fields,
  so the output line is `true`.

A value that is not of the type of its field is an error that names the field.

```text
type point = { x: num, y: num }
let p = point { x: 1, y: "two" }
print(p)
```

```text
point_bad.as:2:23: error: the field 'y' of point must be num, not "two"
   │
 2 │ let p = point { x: 1, y: "two" }
   │                       ^
  in top level (point_bad.as:2)
```

A field that is missing is an error as well.

```text
type point = { x: num, y: num }
let p = point { x: 1 }
print(p)
```

```text
point_missing.as:2:9: error: the field 'y' of point is missing
   │
 2 │ let p = point { x: 1 }
   │         ^
```

A function written beside the type becomes a method of it when its first parameter has the type
of the record.

```assay
type point = { x: num, y: num }

fn norm(v: point, scale: num = 1) -> num { (v.x * v.x + v.y * v.y) * scale }

let a = point { x: 3, y: 4 }
print(a.norm())
print(a.norm(2))
print(norm(a))
```

```output
25
50
25
```

- Line 1 defines `point`.
- Line 3 defines `norm`, whose first parameter `v` is a `point`, and a second parameter `scale`
  with a default of 1.
- Line 5 makes `a`, a `point` with `x` 3 and `y` 4.
- Line 6 calls `a.norm()`. It means `norm(a)`, and gives 3 times 3 plus 4 times 4, which makes
  the output line `25`.
- Line 7 calls `a.norm(2)`, which passes 2 for `scale` and makes the output line `50`.
- Line 8 calls `norm(a)` as a plain function, which makes the output line `25` again.

## Types with a layout

The types `u8 u16 u32 i8 i16 i32 f32 f64` and the bit fields `u1` to `u7` say how a value lies
in bytes. A record of such types has a layout, and the word `big` or `little` after its braces
says the byte order. The name of a type in an expression gives its description: `size` is the
number of bytes, `fields` lists the names of the fields, and `encode` and `decode` turn values
into bytes and back.

```assay
use bytes

type kind = u8 where it < 4
type header = { version: u4, flags: u4, kind: kind, length: u16 } big

let wire = header.encode(header { version: 1, flags: 0, kind: 2, length: 300 })
print(header.size, header.fields)
print(bytes.hex_encode(wire))
print(header.decode(wire))
print(try header.decode("\x10\x09\x00\x01") catch e { e.data })
print(try header.decode("\x10") catch e { e.data })
```

```output
4 ["version", "flags", "kind", "length"]
1002012c
header { version: 1, flags: 0, kind: 2, length: 300 }
range
size
```

- Line 1 loads the `bytes` module, which has `bytes.hex_encode`.
- Line 3 defines `kind`, a `u8` that must be below 4.
- Line 4 defines `header` with a 4 bit version, a 4 bit flags field, a `kind` and a 16 bit
  length, in big endian order.
- Line 6 encodes a header. The two 4 bit fields share the first byte, so it is `10`. The kind is
  the byte `02`. The length 300 is `012c` in big endian.
- Line 7 prints the size, which is 4 bytes, and the names of the fields. That makes the first
  output line.
- Line 8 prints the bytes as hex, which makes the output line `1002012c`.
- Line 9 decodes them back, which makes the output line `header { version: 1, flags: 0, kind: 2,
  length: 300 }`.
- Line 10 decodes a header whose kind byte is 9. That breaks the type `kind`, and the failure
  has the data `"range"`, which is the output line `range`.
- Line 11 decodes one byte, which is too short, and the failure has the data `"size"`.

Bit fields in a row must fill whole bytes. Otherwise the load fails and names the field after
which a byte ends unfilled.

```text
type head = { version: u4, flags: u3, length: u16 } big
print(head.size)
```

```text
gap.as:1:28: error: the byte that ends at the field 'flags' of head leaves 1 of its 8 bits unfilled
   │
 1 │ type head = { version: u4, flags: u3, length: u16 } big
   │                            ^
```

The two fields use 4 and 3 bits, which leaves 1 bit of the byte unfilled. Changing `u3` to `u4`
fixes it, as `header` above does.

A field wider than a byte needs the byte order.

```text
type header = { version: u8, length: u16 }
print(header.size)
```

```text
header_order.as:1:30: error: header holds u16 length, so say big or little after its braces
   │
 1 │ type header = { version: u8, length: u16 }
   │                              ^
```

Adding `big` after the closing brace fixes it, as `header` above does.

A field may take its size from a field before it. `bytes(n)` is a string of `n` bytes, and
`[T; n]` is an array of `n` items. A record may be a field of another record, and its bytes lie
inline.

```assay
use bytes

type head = { kind: u8, length: u16 } big
type frame = { head: head, body: bytes(head.length), tail: u8 }

let f = frame { head: head { kind: 1, length: 3 }, body: "abc", tail: 9 }
let wire = frame.encode(f)
print(frame.size, frame.min_size)
print(bytes.hex_encode(wire))
print(frame.decode(wire) == f)
print(try frame.decode("\x01\x00\x09abc\x07") catch e { e.data })
```

```output
nil 4
01000361626309
true
size
```

- Line 3 defines `head` with a kind and a 16 bit length.
- Line 4 defines `frame` with a `head`, a `body` whose size is `head.length`, and a tail byte.
  The body has no fixed size, so `frame` has no fixed size.
- Line 6 makes a frame whose body `"abc"` has 3 bytes, which agrees with the length 3.
- Line 8 prints `frame.size`, which is `nil`, and `frame.min_size`, which is 4, the bytes around
  the sized field. That is the output line `nil 4`.
- Line 9 prints the encoded bytes: `01` for the kind, `0003` for the length, `616263` for
  `"abc"` and `09` for the tail. That is the output line `01000361626309`.
- Line 10 decodes the bytes and compares the result with `f`, which gives `true`.
- Line 11 decodes bytes whose length field says 9 while only 4 bytes follow. Decode checks the
  sizes first and fails with the data `"size"`.

`T.decode_at(text, at)` reads one value that starts at byte `at` and gives `[value, next]`, so a
stream of values is read by calling it again with `next`.

```assay
type item = { size: u8, body: bytes(size) }

let stream = "\x02ab\x01c\x03xyz"
var at = 0
for at < len(stream) {
    let [one, next] = item.decode_at(stream, at)
    print(at, next, one.body)
    at = next
}
```

```output
0 3 ab
3 5 c
5 9 xyz
```

- Line 1 defines `item` with a size byte and a body of that many bytes.
- Line 3 holds three items in one string: `\x02ab`, `\x01c` and `\x03xyz`.
- Line 4 starts `at` at 0.
- Line 5 repeats while `at` is before the end of the string.
- Line 6 decodes the item that starts at `at`. `decode_at` gives the value and the byte after it,
  and the pattern names them `one` and `next`.
- Line 7 prints `at`, `next` and the body, and line 8 moves `at` to `next`.
- The first pass reads the size 2 and the body `ab`, and prints `0 3 ab`.
- The second pass starts at byte 3, reads the size 1 and the body `c`, and prints `3 5 c`.
- The third pass starts at byte 5, reads the size 3 and the body `xyz`, and prints `5 9 xyz`.

A choice with numbers gives a number to each alternative and names the type that holds the
numbers with `as`.

```assay
type kind = ping: 1 | pong: 2 | data: 3 as u8
type head = { kind: kind, length: u16 } big

print(ping, data, head.decode("\x03\x00\x09"))
print(try head.decode("\x04\x00\x09") catch e { e.data })
```

```output
1 3 head { kind: 3, length: 9 }
range
```

- Line 1 defines `kind` with the alternatives `ping`, `pong` and `data`, numbered 1, 2 and 3 and
  held as a `u8`.
- Line 2 defines `head` with a `kind` and a length.
- Line 4 prints `ping`, which is 1, `data`, which is 3, and the decode of three bytes. The first
  byte is 3, which is `data`. That is the output line `1 3 head { kind: 3, length: 9 }`.
- Line 5 decodes a first byte of 4, which is no alternative, so the failure has the data
  `"range"`.

Before the program runs, the check pass proves for each type with a layout that
`decode(encode(v)) == v` on small values, and that `decode` of hostile bytes gives a value of
the type or fails and never faults. A `where` test that faults on some bytes breaks the second
law.

```text
type slot = { n: u8 } where [1, 2, 3][it.n] > 0
print(slot.size)
```

```text
slot_bad.as:1:6: error: the law of slot breaks: decode of the bytes ff faults
   │
 1 │ type slot = { n: u8 } where [1, 2, 3][it.n] > 0
   │      ^
slot_bad.as:1:38: error: index 255 is out of range (0 to 2)
   │
 1 │ type slot = { n: u8 } where [1, 2, 3][it.n] > 0
   │                                      ^
  in the test of slot (slot_bad.as:1)
```

The test indexes an array of three items with `it.n`. The bytes `ff` give 255, so decode faults.
The test must guard the index.

```assay
type slot = { n: u8 } where it.n < 3 and [1, 2, 3][it.n] > 0
print(slot.size)
```

```output
1
```

- Line 1 adds `it.n < 3 and` before the index. The `and` skips the index when the number is 3
  or more.
- Line 2 prints the size, 1, which makes the output line `1`.

The [packet example](../examples/packet.as) puts a header, a message kind and a method together.
The [frame example](../examples/frame.as) reads three frames of a protocol from one string, each
with a sync byte, a header, a body, and a crc that a `where` test checks.

## Errors

An error is one of two kinds.

```mermaid
flowchart LR
  failure["failure<br/>error(...), a missing file,<br/>text that is not JSON"]
  fault["fault<br/>a bad index, a wrong kind,<br/>a broken type, assert"]
  failure ==> caught["try catches it"]
  fault ==> ends["the program ends"]
```

A failure is a refusal by the outside world: a missing file, text that is not JSON. `try`
catches it. A fault is a mistake in the program: a bad index, a value of the wrong kind, a
broken type. It ends the program, and the check pass exists to find it first.

```assay
use fs

let text = try fs.read("/no/such/file") catch e { "" }
print(len(text))

try fs.read("/no/such/file") catch e {
    print(e.message)
    print(e.data)
    print(e.line)
}
```

```output
0
fs.read: '/no/such/file' was not found
not_found
6
```

- Line 1 loads `fs`.
- Line 3 reads a file that does not exist. `fs.read` raises a failure, `try` catches it, and
  the `catch` block gives the empty string. Line 4 prints its length, which makes the output
  line `0`.
- Line 6 reads it again and handles the failure in a block.
- Line 7 prints the message, which makes the output line
  `fs.read: '/no/such/file' was not found`.
- Line 8 prints the data of the failure, which makes the output line `not_found`.
- Line 9 prints the line of the program where it was raised, which makes the output line `6`.

`try` does not hide a fault.

```text
let xs = [1, 2, 3]
let result = try xs[9] catch e { 0 }
print(result)
```

```text
fault.as:2:20: error: index 9 is out of range (0 to 2)
   │
 2 │ let result = try xs[9] catch e { 0 }
   │                    ^
  in top level (fault.as:2)
```

Line 2 reads index 9 of an array with three items. The program ends. The fix is to test first.

```assay
let xs = [1, 2, 3]
let result = when { len(xs) > 9 -> xs[9], else -> 0 }
print(result)
```

```output
0
```

- Line 2 tests `len(xs) > 9`, which is `false`, so the `when` takes `else` and gives 0.
- Line 3 prints it, which makes the output line `0`.

`error(message, data)` raises a failure of your own. The caught value has `message`, `data`,
`file`, `line` and `trace`.

```assay
fn port_of(given: str) -> int {
    let n = num(given) ?? error("not a number: {given}", "bad_port")
    when { n < 1 or n > 65535 -> { error("out of range", "bad_port") } }
    return n
}

print(port_of("8080"))
print(try port_of("eighty") catch e { e.data })
print(try port_of("70000") catch e { e.message })
```

```output
8080
bad_port
out of range
```

- Lines 1 to 5 define `port_of`. It reads the number in the text, and `??` gives an error when
  `num` gives `nil`. A number outside 1 to 65535 raises another.
- Line 7 prints `port_of("8080")`, which makes the output line `8080`.
- Line 8 calls it with `"eighty"`. `num` gives `nil`, so `error` raises a failure with the data
  `"bad_port"`. The `catch` block gives `e.data`, which makes the output line `bad_port`.
- Line 9 calls it with `"70000"`. The `when` raises `"out of range"`, which makes the output
  line `out of range`.

A failure that nothing catches ends the program and prints its message, the source line and the
active calls.

```text
fn port_of(given: str) -> int {
    let n = num(given) ?? error("not a number: {given}", "bad_port")
    return n
}

print(port_of("eighty"))
```

```text
uncaught.as:2:32: error: not a number: eighty
   │
 2 │     let n = num(given) ?? error("not a number: {given}", "bad_port")
   │                                ^
  in port_of (uncaught.as:2)
  in top level (uncaught.as:6)
```

The message names the file, the line and the column. The lines after the excerpt list the calls
that were active, innermost first.

A misspelled name comes with the closest known one, and a label shows where that one is
defined.

```text
fn total(items: array) -> num { 0 }
print(totl([1, 2, 3]))
```

```text
typo.as:2:7: error: unknown name 'totl', did you mean 'total'?
   │
 1 │ fn total(items: array) -> num { 0 }
   │    ----- 'total' is defined here
 2 │ print(totl([1, 2, 3]))
   │       ^^^^
```

## Arrays, maps and strings

```assay
let words = "the cat and the hat jumped".split(" ")
let counts = [:]
for w in words { counts[w] = (counts[w] ?? 0) + 1 }

let [first, ...others] = words
print(first, len(others))
print(counts["the"], counts.keys().join(","))
print(words.filter(fn (w) { len(w) > 3 }))
print(words.map(fn (w) { w.upper() }).join(" "))
print("  padded ".trim().replace("ed", "ing"))
```

```output
the 5
2 the,cat,and,hat,jumped
["jumped"]
THE CAT AND THE HAT JUMPED
padding
```

- Line 1 splits a string at each space into an array of six words.
- Line 2 defines an empty map. Line 3 counts each word: it reads the count so far, or 0 when the
  word is new, and adds 1.
- Line 5 takes the array apart into `first` and an array `others` of the five that remain.
- Line 6 prints `first` and the length of `others`, which makes the output line `the 5`.
- Line 7 prints the count of `"the"` and the keys joined with commas, which makes the output
  line `2 the,cat,and,hat,jumped`.
- Line 8 keeps the words that are longer than 3 letters, which makes the output line
  `["jumped"]`.
- Line 9 turns each word to upper case and joins them with spaces, which makes the output line
  `THE CAT AND THE HAT JUMPED`.
- Line 10 trims the spaces from `"  padded "` and replaces `ed` with `ing`, which makes the
  output line `padding`.

`let [a, ...rest] = xs` and `let { x, y } = point` take a value apart.

```assay
let point = ["x": 3, "y": 4]
let { x, y: height } = point
let [a, [b, c]] = [1, [2, 3]]
print(x, height, a + b + c)
```

```output
3 4 6
```

- Line 1 defines a map with the keys `"x"` and `"y"`.
- Line 2 reads `x` into a name `x` and `y` into the name `height`.
- Line 3 takes apart an array that holds an array, and defines `a`, `b` and `c`.
- Line 4 prints `x`, `height` and `a + b + c`, which makes the output line `3 4 6`.

The pages for [string](lib/string.md), [array](lib/array.md) and [map](lib/map.md) list every
method.

## Once types

A type marked `once` holds values that must each be handed to exactly one function that takes the
type. The loader follows each value on every path through its block.

```assay
type mask = u32 once

fn take(bits: u32) -> mask { bits }
fn release(m: mask) -> nil { }

fn work(fast: bool) -> nil {
    let m = take(3)
    when {
        fast -> release(m)
        else -> release(m)
    }
}

work(true)
print("released")
```

```output
released
```

- Line 1 defines `mask` as a `u32` marked `once`.
- Line 3 defines `take`, which gives a `mask`. Line 4 defines `release`, which takes one and ends
  its life.
- Line 7 makes a mask with `take(3)` and names it `m`.
- Lines 8 to 11 hand `m` on in both arms of the `when`, so each path hands it on once.
- Line 14 calls `work(true)`, which prints nothing itself.
- Line 15 prints `released` as the output line.

An arm that leaves the value behind is a load error.

```text
type mask = u32 once

fn take(bits: u32) -> mask { bits }
fn release(m: mask) -> nil { }

fn work(fast: bool) -> nil {
    let m = take(3)
    when {
        fast -> release(m)
        else -> { print("kept") }
    }
}

work(true)
```

```text
once_arm.as:8:5: error: this when hands the once value m on in some arms only
    │
  8 │     when {
    │     ^^^^
    ┆
 10 │         else -> { print("kept") }
    │                 - m is not handed on here
```

The `else` arm prints and never releases `m`, and a label marks it. A value handed on twice is
an error as well.

```text
type mask = u32 once

fn take(bits: u32) -> mask { bits }
fn release(m: mask) -> nil { }

fn work() -> nil {
    let m = take(3)
    release(m)
    release(m)
}

work()
```

```text
once_twice.as:7:9: error: the once value m is handed on 2 times
   │
 7 │     let m = take(3)
   │         ^
 8 │     release(m)
   │             - m is handed on here
 9 │     release(m)
   │             - m is handed on here
```

Lines 8 and 9 both release `m`, and a label marks each. The message names the value and the
count. The [lease example](../examples/lease.as) takes buffer slots as once values that every arm
of a `when` gives back.

## The collector and regions

The collector frees values that no name can reach. `gc.region(f)` calls `f()` and gives its
result. When `f` returns, the heap frees at once everything `f` made except its result, so work
done per packet or per request leaves the heap as it found it.

```assay
use gc

fn handle(id: int) -> int {
    let scratch = []
    for i in 0..1000 { scratch.push([id, i]) }
    return len(scratch)
}

gc.collect()
let before = gc.stats()["bytes"]
var served = 0
for id in 0..50 {
    served += gc.region(fn () { handle(id) })
}
gc.collect()
let after = gc.stats()["bytes"]
print(served)
print(after <= before + 1000)
```

```output
50000
true
```

- Line 1 loads `gc`.
- Lines 3 to 7 define `handle`, which builds an array of 1000 small arrays and gives its length,
  1000.
- Line 9 runs the collector and line 10 reads the bytes the heap holds.
- Lines 11 to 14 call `handle` 50 times, each time inside `gc.region`. Each region gives its
  result, and the array of each call is freed when its region ends.
- Line 15 runs the collector again and line 16 reads the bytes the heap holds.
- Line 17 prints `served`, 50 times 1000, which makes the output line `50000`.
- Line 18 compares the heap before and after. It holds no more than before, which makes the
  output line `true`.

If a value that the region made is still held by something older, the run stops.

```text
use gc

let kept = []
gc.region(fn () { kept.push([1, 2]) })
```

```text
region_held.as:4:10: error: an array made in gc.region is still held after the region ends
   │
 4 │ gc.region(fn () { kept.push([1, 2]) })
   │          ^
  in top level (region_held.as:4)
```

The array `kept` was made before the region, and the region pushed a new array into it. That
array outlives the region, so the run stops. The [requests example](../examples/requests.as)
handles three requests with a region each and prints the object count before and after.

## Simulated memory and device registers

`memory.at(T, address)` gives a pointer to a record of type `T` in a simulated memory of bytes.
After the type of a field a record says how a device holds it. `ro` fields may only be read and
`wo` fields only written. A write of a 1 bit to a `w1c` field clears that bit, and `reset n`
gives the value of the field before the first write.

```assay
use bytes
use memory

type uart = {
    data: u8 wo,
    status: u8 ro reset 96,
    flags: u8 w1c reset 255
} little

let port = memory.at(uart, 268435456)
print(bytes.hex_encode(memory.read(268435456, 3)))
port.data = 65
port.flags = 15
print(port.status)
print(port.flags)
print(bytes.hex_encode(memory.read(268435456, 3)))
print(memory.at(uart, 268435456) == port)
print(port)
```

```output
0060ff
96
240
4160f0
true
uart at 268435456
```

- Lines 4 to 8 define `uart` with three byte fields. `data` is write only. `status` is read only
  and resets to 96. `flags` clears on a write of 1 and resets to 255.
- Line 10 makes a pointer at address 268435456. This writes the reset values.
- Line 11 reads the three bytes there, which makes the output line `0060ff`. The data byte holds
  0, the status holds 96, which is `60` in hex, and the flags hold 255.
- Line 12 writes 65 to `data`, which becomes the byte `41`.
- Line 13 writes 15 to `flags`. Each 1 bit of 15 clears that bit of 255, which leaves 240.
- Line 14 prints `port.status`, which makes the output line `96`.
- Line 15 prints `port.flags`, which makes the output line `240`.
- Line 16 reads the three bytes again and prints `4160f0`.
- Line 17 compares a new pointer to the same type and address with `port`, which gives `true`.
- Line 18 prints the pointer, as `uart at 268435456`.

Reading a field that the device only takes is a fault.

```text
use memory

type uart = {
    data: u8 wo,
    status: u8 ro reset 96,
    flags: u8 w1c reset 255
} little

let port = memory.at(uart, 268435456)
print(port.data)
```

```text
uart_wo.as:10:12: error: uart.data is write only
    │
 10 │ print(port.data)
    │            ^
  in top level (uart_wo.as:10)
```

Writing a field that the device only gives is a fault too.

```text
use memory

type uart = {
    data: u8 wo,
    status: u8 ro reset 96,
    flags: u8 w1c reset 255
} little

let port = memory.at(uart, 268435456)
port.status = 1
```

```text
uart_ro.as:10:6: error: uart.status is read only
    │
 10 │ port.status = 1
    │      ^
  in top level (uart_ro.as:10)
```

The [driver example](../examples/driver.as) sends bytes through a uart whose status register is
`ro` and whose flags are `w1c`.

## Macros

`macro name(a, b) { body }` defines a function that runs while the program loads. A call of it
gets the source text of each argument as a string and gives a string of Assay code, which takes
the place of the call.

```assay
macro twice(body) { "{body}\n{body}" }

var count = 0
twice(count += 1)
print(count)
```

```output
2
```

- Line 1 defines `twice`. It gives its argument twice, with a line break between.
- Line 3 defines `count` as 0.
- Line 4 calls `twice(count += 1)`. The loader replaces it with the two lines `count += 1` and
  `count += 1`.
- Line 5 prints `count`, which makes the output line `2`.

A macro can define functions and types that the rest of the file uses.

```assay
macro shown(e) { "[\"{e}\", {e}]" }

macro getters(kind, names) {
    var out = ""
    for name in names.split(" ") {
        out = out + "fn {kind}_{name}(v: {kind}) -> num \{ v.{name} }\n"
    }
    return out
}

type point = { x: num, y: num }
getters(point, "x y")

print(shown(1 + 2))
print(point_y(point { x: 3, y: 4 }))
```

```output
["1 + 2", 3]
4
```

- Line 1 defines `shown`. Its result is an array that holds the text of its argument and the
  value of it.
- Lines 3 to 9 define `getters`. For each name in the text it writes a function `kind_name`
  that reads that field. The `\{` in the string is a literal brace of the code it writes.
- Line 11 defines `point`.
- Line 12 calls `getters(point, "x y")`. It defines `point_x` and `point_y`.
- Line 14 prints `shown(1 + 2)`. The text of the argument is `1 + 2` and its value is 3, which
  makes the output line `["1 + 2", 3]`.
- Line 15 prints `point_y(point { x: 3, y: 4 })`, which makes the output line `4`.

The [names example](../examples/names.as) writes a choice and a function that names each
alternative from one list of words, and the code after the call uses both.

## Tasks and channels

`spawn f(args)` runs a call on another thread and gives a task at once. `wait` gives its
result. A task gets copies of its arguments and sees the definitions of the program, never its
variables, so two tasks cannot change the same value.

```assay
fn square(n: int) -> int { n * n }

fn feed(out: any, count: int) -> nil where type(out) == "channel" {
    for i in 0..count { out.send(i) }
    out.close()
}

let tasks = [1, 2, 3].map(fn (n) { spawn square(n) })
print(tasks.map(fn (t) { t.wait() }))

let numbers = channel(4)
let feeder = spawn feed(numbers, 5)
var total = 0
for v in numbers { total += v }
feeder.wait()
print(total)
```

```output
[1, 4, 9]
10
```

- Line 1 defines `square`. Lines 3 to 6 define `feed`, which sends the numbers 0 up to `count`
  into a channel and closes it.
- Line 8 spawns `square` three times, once for each number. Each call runs as a task.
- Line 9 waits for each task and prints the results, which makes the output line `[1, 4, 9]`.
- Line 11 makes a channel that holds 4 values.
- Line 12 spawns `feed` to fill it with 0, 1, 2, 3 and 4.
- Line 14 takes values from the channel until it is closed and adds them. The sum of 0 to 4 is
  10.
- Line 15 waits for the feeder to end.
- Line 16 prints the sum, which makes the output line `10`.

A channel carries values between tasks. `send` waits while it is full, and `for v in ch` takes
values until it is closed. A task cannot read a `var` of the top level.

```text
var shared = 0

fn peek() -> int { shared }

let t = spawn peek()
print(t.wait())
```

```text
task_var.as:6:13: error: 'shared' is a var of the top level, which a task cannot read
   │
 6 │ print(t.wait())
   │             ^
  in peek (task_var.as:3)
  in top level (task_var.as:6)
```

The task that line 5 spawns runs `peek`, which reads `shared`. The fault comes out at `wait` on
line 6. Pass the value as an argument to give the task a copy.

`receive` takes one value, and on a channel that is closed and empty it raises a failure with
the data `"closed"`.

```assay
let box = channel(1)
box.send("one")
print(box.receive())
box.close()
print(try box.receive() catch e { e.data })
```

```output
one
closed
```

- Line 1 makes a channel of capacity 1.
- Line 2 sends the string `"one"`, and line 3 receives it and prints it, which makes the output
  line `one`.
- Line 4 closes the channel.
- Line 5 receives from a closed and empty channel. The failure has the data `"closed"`, and the
  `catch` block gives it, which makes the output line `closed`.

## Modules

`use name` at the top of a file gives a module that is inside the binary. Nothing else has to
be installed. The names of the module are read with its name in front.

```assay
use math
use json
use regex

print(math.sqrt(16), math.max(3, 7))
print(json.parse("[1, \{\"a\": true}]")[1]["a"])
print(regex.replace_all("\\d+", "room 12, floor 3", "N"))
```

```output
4 7
true
room N, floor N
```

- Lines 1 to 3 load `math`, `json` and `regex`.
- Line 5 prints `math.sqrt(16)` and `math.max(3, 7)`, which makes the output line `4 7`.
- Line 6 parses a JSON text and reads the key `"a"` of its second item, which makes the output
  line `true`.
- Line 7 replaces each run of digits in the text with `N`, which makes the output line
  `room N, floor N`.

The [library page](lib/README.md) lists every module.

Any other name is a file of your own. `use geo.shapes` reads `geo/shapes.as` from the folder of
the main file and gives the name `shapes`. Only the names that the file marks `pub` can be read
from outside it.

```text
# geo/shapes.as
pub type point = { x: num, y: num }
pub fn area(w: num, h: num) -> num { w * h }
fn hidden() -> num { 1 }

# main.as
use geo.shapes

let corner = shapes.point { x: 3, y: 4 }
print(shapes.area(corner.x, corner.y))
```

```bash
assay main.as
```

```text
12
```

- `geo/shapes.as` marks `point` and `area` as `pub`. The function `hidden` stays private.
- Line 1 of `main.as` loads the file. Line 3 makes a point with the name of the file in front
  of the type.
- Line 4 calls `shapes.area(3, 4)` and prints it, which makes the output `12`.

Reading a name that the file does not mark `pub` is an error.

```text
# hidden.as
use geo.shapes

print(shapes.hidden())
```

```bash
assay hidden.as
```

```text
hidden.as:3:14: error: shapes has no pub 'hidden'
   │
 3 │ print(shapes.hidden())
   │              ^
```

A description file `geo/lines.asd` beside `geo/lines.as` lists the types and the first lines of
the functions that other files may use, without bodies. The loader checks the file against it.

```text
# geo/lines.as
pub fn area(w: num, h: num) -> num { w * h }
pub fn square(w: num) -> num { area(w, w) }

# geo/lines.asd
fn area(w: num, h: num) -> num
fn square(w: num) -> num

# desc.as
use geo.lines

print(lines.square(3))
```

```bash
assay desc.as
```

```text
9
```

- `lines.asd` gives `area` and `square`, so both are visible from outside, with no `pub` needed.
- `desc.as` calls `lines.square(3)`, which calls `area(3, 3)` and prints 9.

A function that differs from its description is a load error.

```text
# geo/ds.as
fn area(w: num) -> num { w * w }
fn square(w: num) -> num { area(w) }

# geo/ds.asd
fn area(w: num, h: num) -> num
fn square(w: num) -> num

# desc2.as
use geo.ds
print(ds.square(3))
```

```bash
assay desc2.as
```

```text
geo/ds.as:1:1: error: area differs from geo/ds.asd, which says fn area(w: num, h: num) -> num
   │
 1 │ fn area(w: num) -> num { w * w }
   │ ^
```

The description says `area` takes two parameters and the file defines it with one. The
[bank example](../examples/bank.as) uses `bank/account.as`, whose description hides one helper.

## Fixed code and assay build

A function marked `fixed` uses only numbers, booleans and types of bits, and the loader proves
that it allocates nothing.

```assay
fixed fn mean(a: num, b: num) -> num { (a + b) / 2 }

print(mean(3, 4))
```

```output
3.5
```

- Line 1 defines `mean` as a fixed function of two numbers. It adds them and halves the sum.
- Line 3 prints `mean(3, 4)`, which makes the output line `3.5`.

A fixed function that makes an array is a load error.

```text
fixed fn label(n: int) -> int {
    let names = ["a", "b"]
    return len(names) + n
}

print(label(1))
```

```text
alloc.as:2:17: error: the fixed function label makes an array, and fixed code allocates nothing
   │
 2 │     let names = ["a", "b"]
   │                 ^
```

Line 2 writes an array, which allocates, so the loader refuses it. A number allocates nothing.

```assay
fixed fn label(n: int) -> int {
    let count = 2
    return count + n
}

print(label(1))
```

```output
3
```

- Line 2 defines `count` as 2.
- Line 3 returns `count + n`. For `label(1)` that is 3, which makes the output line `3`.

A fixed function can compute a check byte over a value.

```assay
fixed fn crc8(crc: u8, byte: u8) -> u8 {
    var c = crc ^ byte
    for i in 0..8 {
        c = when {
            c & 128 != 0 -> u8.wrap((c << 1) ^ 7)
            else -> u8.wrap(c << 1)
        }
    }
    return c
}

let data = [72, 105]
var sum = 0
for b in data { sum = crc8(sum, b) }
print(crc8(0, 1))
print(sum)
```

```output
7
235
```

- Lines 1 to 10 define `crc8`. It combines the byte with the running value, then repeats 8
  times: shift `c` left by one bit, and when the top bit was set, mix in 7. `u8.wrap` keeps each
  value to 8 bits.
- Line 12 defines the two bytes of the text `Hi`.
- Lines 13 and 14 start a sum at 0 and fold each byte into it.
- Line 15 prints `crc8(0, 1)`, which makes the output line `7`.
- Line 16 prints the check byte of `Hi`, which makes the output line `235`.

`assay build` turns a program of such functions into a binary through Mettle, also for another
processor.

```bash
assay build -o crc crc.as
assay build --target riscv64-linux -o crc crc.as
qemu-riscv64 ./crc
```

- The first line writes `crc.mettle` and builds the binary `crc` for this machine.
- The second line builds for the target `riscv64-linux`. `--target` takes any target of Mettle.
- The third line runs that binary under an emulator.

The [checksum example](../examples/checksum.as) computes a crc8 in fixed functions, and
`assay build examples/checksum.as` makes a program that prints the same two lines.

## Speed and native code

A function whose parameters are all `num` or `int`, and whose body only computes with numbers,
runs as machine code. Nothing has to be asked for.

```assay
fn fib(n: int) -> int { when { n < 2 -> n, else -> fib(n - 1) + fib(n - 2) } }

print(fib(32))
```

```output
2178309
```

- Line 1 defines `fib`, which calls itself twice for each number of 2 or more.
- Line 3 prints `fib(32)`, which makes the output line `2178309`. Both parameter and result are
  `int` and the body only computes, so `fib` runs as machine code.

`assay -d file.as` prints the bytecode and marks such a function with `native`.

```bash
assay -d fib.as | head -1
```

```text
proto 0: arity 1, slots 2, ups 0, native
```

`--no-native` runs every function in the interpreter. Both ways give the same result for every
input.

## Embedding in Mettle

A Mettle program runs Assay code through `assay/embed`, which gives Assay its own modules with
the calls that register the built in ones. [embedding.md](embedding.md) lists the functions, and
[examples/host.mettle](../examples/host.mettle) is a full host.

## The command line

```bash
assay FILE ARGUMENTS
assay -e CODE ARGUMENTS
assay -i
assay -f FILE
assay -f -w FILES
assay build [-o OUT] [--target TRIPLE] FILE
```

- `assay file.as` checks the program, then runs it. The arguments after the file reach the
  program through `env.args`.

```bash
assay args.as one two
```

```text
["one", "two"]
```

- `assay -c file.as` checks the program and does not run it.
- `assay -u file.as` runs it without the check pass.
- `assay -d file.as` prints the bytecode and does not run it.
- `assay -e 'print(1 + 1)'` runs code from the command line.

```bash
assay -e 'print(1 + 1)'
```

```text
2
```

- `assay -i` reads lines and runs each one.
- `assay -f file.as` prints the file with its spaces set by fixed rules, and `-f -w` writes it
  back.

```text
fn   add(a:num,b:num)->num{a+b}
for i in 0 .. 3{total+=add(i,- 1)}
```

```bash
assay -f messy.as
```

```text
fn add(a: num, b: num) -> num { a + b }
for i in 0..3 { total += add(i, -1) }
```

- `--fuel N`, `--memory N` and `--depth N` end a program that goes past the limit.

```bash
assay --fuel 1000 -e 'for { }'
```

```text
code:1:1: error: out of fuel
   │
 1 │ for { }
   │ ^
  in top level (code:1)
```

- `assay -v` prints the version and `assay -h` the usage.

The exit status is 0 when the program ends, 1 when it has an error, the number given to
`os.exit`, and 2 when the command line is wrong. The [reference](reference.md) lists every
option.
