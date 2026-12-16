# Assay language reference

## Command line

```bash
assay FILE ARGUMENTS
assay -e CODE ARGUMENTS
assay -i
assay -f FILE
assay -f -w FILES
assay build [-o OUT] [--target TRIPLE] FILE
```

`assay FILE` checks the program, then runs it. The arguments after the file reach the
program through [`os.args`](lib/os.md).

- `-e CODE` runs the code given on the command line.
- `-i` reads lines and runs each one. A line that leaves a bracket open goes on with the next.
- `-c` runs the check pass, prints what it did with each function and which `when` arms no
  call reached, and does not run the program.
- `-u` runs the program without the check pass.
- `-d` prints the bytecode and does not run the program. `-r` runs it as well.
- `--no-native` runs every function in the interpreter.
- `-f` prints each file in the [format](#format) of the examples and does not run it. With
  `-w` it writes each file back and prints the names of the files it changed.
- `--fuel N` ends the program after N calls and loop passes.
- `--memory N` ends the program when its values hold more than N megabytes.
- `--depth N` ends the program when calls nest deeper than N.
- `-v` prints the version and `-h` the usage.
- `build` checks the program, writes it as Mettle to `OUT.mettle` and runs `mettle` to build
  the binary `OUT`. `OUT` is the file without `.as` unless `-o` names it. `--target` takes a
  target of Mettle, such as `riscv64-linux`. The program must be [fixed code](#fixed-code).

The exit status is 0 when the program ends, 1 when it has an error, the number given to
`os.exit`, and 2 when the command line is wrong.

## How a program starts

```mermaid
flowchart LR
  text["source text"] ==> load["load<br/>syntax, names, uses"]
  load ==> check["check pass<br/>functions on small values,<br/>check statements"]
  check ==> run["run"]
  load -. error .-> stop["print the error, status 1"]
  check -. error .-> stop
```

Loading reads the file and every file it uses. An unknown name, a name defined twice, a
name that is never used, an assignment to a constant and a use that leads back to its own
file are errors here, before any line runs.

Loading also works out the kind of each value it can, from literals and types. An operation
that is a fault for those kinds is a load error: `"a" + 1`, a call with the wrong number of
arguments, or a string passed to a parameter of type `int`. A type that loading has shown
to hold is not tested again when the program runs. A `when` over choices or booleans that
leaves a combination unanswered, and a function at the top level with no type for a parameter
or its result, are load errors as well.

The error for an unknown name or type ends with the closest visible name, as in
`unknown name 'totl', did you mean 'total'?`. The fault for a missing property, method or
member of a module ends the same way. A name is close when one letter is wrong, missing, added
or swapped with its neighbour. A name of six letters or more may differ in two such places.

A word or a symbol that other languages use is a load error that says what to write, as in
`Assay has no 'while': write for test { }, or for { } with a break`. The words are `if`,
`else`, `elif`, `switch`, `match`, `cond`, `while`, `loop`, `def`, `const`, `fun`, `func`,
`function`, `ret`, `printf` and `fmt`, and the symbols are `&&`, `||` and `!`.

## Values

- `nil`, `true` and `false`.
- Numbers are held as 64 bit floats: `42`, `3.5`, `1e3`. A whole number is exact up to
  9007199254740992. The layout types `u1` to `u7`, `u8`, `u16`, `u32`, `i8`, `i16`, `i32`,
  `f32` and `f64` are numbers narrowed to a range, and they fix the bits a value takes when it
  is encoded. They do not change how a running program holds the number.
  `0x2A` and `0b101010` are 32 bit signed literals. `'a'` is the number of
  that byte.
- Strings are bytes that never change: `"text"`. The escapes are
  `\n \t \r \v \\ \" \{ \xHH`, and `{expression}` puts a value in the text. See
  [string](lib/string.md).
- An array is written `[1, 2]` and the empty one `[]`. See [array](lib/array.md).
- A map is written `["a": 1]` and the empty one `[:]`. See [map](lib/map.md).
- A record is written `point { x: 1, y: 2 }` with the name of its type. See [records](#records).
- A function is written `fn (a, b) { a + b }`.

Two numbers are equal when their values are equal, and two strings when their bytes are. Two
arrays are equal when they hold equal items in the same order, and two maps when they hold
equal values under the same keys. Any other two values are equal only when they are the same
value. Arrays and maps that hold themselves are equal when they have the same shape, and
values nested deeper than 1000 levels are never equal.

## Lines

A statement ends at the end of its line. `;` parts two statements that share a line.

```assay
let a = 1; let b = 2
let sum = a +
    b
let text = [a, b]
    .map(fn (n) { n * 2 })
    .join(" ")
print(sum, text) # prints 3 and the text 2 4
```

- A line goes on when it ends inside `( )` or `[ ]`, or inside the `{ }` of a record, of a
  pattern or of a value in a string.
- A line goes on when it ends with a binary operator, a comma, `->` or `=`.
- A line goes on when the next line starts with `.`, with `catch` or with a binary operator
  other than `-`.
- A line that starts with `-`, `[` or `(` starts a statement.
- `# text` is a comment that runs to the end of its line.

## Values inside strings

`{expression}` in a string stands for the text of the value, the text `str` gives. Any
expression fits between the braces, and a string in it can hold a `{` of its own. The parts
are evaluated from left to right, once each. A `{` that no `}` closes is a syntax error, and
`\{` is a brace in the text.

```assay
let items = ["pen", "ink"]
let price = 2.5
let line = "{len(items)} items cost {len(items) * price}: {items}"
print(line)
print("the first is {items[0].upper()}, {when { price > 2 -> "dear", else -> "cheap" }}")
```

## Names

`let` defines a constant and `var` a name that an assignment can change. `fn name(...) { }`
defines the constant `name` with a function as its value.

```assay
let limit = 10
var count = 0
count += 1
print("{count} of {limit}")
```

- A name lives from its definition to the end of the block that holds it. A file, a function
  body, a `{ }` block and the body of a loop are blocks.
- A name cannot be defined where a name with the same spelling is visible, and no name can
  reuse a [built in](lib/builtins.md) name.
- Parameters, the names of a `for` loop and the name of a `catch` are constants.
- The value of a `let` or `var` can use the name it defines only when the value is a function
  or holds only functions and literals. A function can so call itself.
- A function can use a name that the top level of its file defines further down. Reading it
  before that definition has run is a fault.
- Each pass of a loop body has its own names. A function made in the body keeps the names of
  the pass that made it.
- A `let` or `var` inside a function or a `{ }` block must be read, by the code of its block
  or by a function made there. `'held' is never used` is the load error for a name that is
  only defined, only assigned, or read only by its own value.
- A `var` inside a function or a `{ }` block must be assigned after its definition.
  `'count' never changes, use let` is the load error. `+= -= *= /= %=` read and assign.
- A name of the top level of a file, a parameter, a name of a `for` loop and the name of a
  `catch` may stay unused.

## Static and lazy

`static name = value` and `lazy name = value` define a constant of the top level of a file, like
`let`, and say when its value is made. A `static` is made once while the program loads, in the
check pass, and the run reads that value without making it again. A `lazy` is made at its first
read and kept, so a program that never reads it never pays for it.

```assay
fn square(n: int) -> int { n * n }

static squares = [0, 1, 2, 3, 4].map(fn (n) { square(n) })
lazy table = squares.map(fn (n) { n * 10 })

print(squares[3], table[4])
```

- The value of a `static` or a `lazy` touches nothing. It names no `var`, no function of the
  library that reaches the world outside the program, such as `print` or `fs.read`, and no
  `spawn`, and neither does any definition it names, followed to the end. A value that does is
  a load error that names the path: `the static seen reads the var count through bump`.
- So the time at which the value is made changes nothing a program can see. A fault in a
  `static` stops the program before it starts. The check pass makes each `lazy` once too, so a
  fault in it shows before the run, and the run makes it again at its first read.
- A task makes each `static` and `lazy` of its own, as it does each `let`.
- `pub` may stand before `static` and `lazy`.

## Patterns

A `let` or `var` can take an array, a map or a record apart and define a name for each part.

```assay
let [width, height] = [4, 3]
let [first, ...others] = ["a", "b", "c"]
let { name, port: at } = ["name": "db", "port": 5432]
var [low, { size }] = [0, ["size": 9]]
low += size
print(width * height, first, others, name, at, low)
```

- `[a, b]` needs an array of exactly two items. Any other count is a fault such as
  `expected 2 items, got 3`.
- `[head, ...rest]` needs at least one item, and `rest` is an array of the others. `...name`
  stands only at the end.
- `{ x, y }` reads the fields `x` and `y` of a record, or the keys `"x"` and `"y"` of a map.
  A missing one is a fault. `{ x: px }` reads `x` and defines `px`.
- A part of a pattern can be a pattern, as in `let [id, { name }] = row`.
- The value is evaluated once, before the names are defined. Each name obeys the rules of
  [names](#names).

## Functions

`fn name(a, b) { body }` defines the constant `name`, at the top level or inside a body.
`fn (a, b) { body }` without a name is a value. The body is a block, and the function gives
the value of the last statement of the block when that is an expression, and `nil` otherwise.
`return value` leaves the function early, and `return` alone gives `nil`.

A call passes exactly as many arguments as the function has parameters. A parameter written
`name = value` may be left out by the caller, and then takes the value, which can read the
parameters before it. Parameters with a default come last.

`o.f(x)` calls `f` with `self` set to `o`. In any other call `self` is `nil`.

A function with a name at the top level of a file gives a [type](#types) to every parameter
and to its result. `-> nil` is the result type of a function called for what it does, and
`any` lets every value through. A function without a name, or inside another function, may
leave its types out. A missing type is an error before the program starts.

```assay
fn greet(name: str, mark: str = "!") -> str { "hello " + name + mark }

fn counter() -> fn {
    var n = 0
    return fn () { n += 1; return n }
}

let next = counter()
next()
print(greet("ann"), greet("bob", "?"), next())
```

## Types

A type says what a parameter, a result or a field must be. It follows the name of a parameter
after `:`, and the closing parenthesis after `->` for the result.

```assay
type nat = int where it >= 0

fn half(n: num) -> num { n / 2 }
fn repeat(text: str, times: nat = 2) -> str { text.repeat(times) }
fn size(text: str?) -> int { when { text == nil -> 0, else -> len(text) } }
fn total(prices: [str: nat]) -> nat {
    var sum = 0
    for name in prices { sum += prices[name] }
    return sum
}
fn longest(words: [str]) -> int {
    var best = 0
    for w in words { when { len(w) > best -> { best = len(w) } } }
    return best
}

print(half(5), repeat("ab"), size(nil), total(["tea": 4, "rice": 12]), longest(["a", "abc"]))
```

A type is one of these, or the name of a type:

- `num` is a number and `int` a number without a fraction.
- `str`, `bool`, `array`, `map`, `record`, `fn` and `nil` name the other kinds of value.
  `record` lets every record through, whatever its type.
- `any` lets every value through.
- `[T]` is an array whose items are all of the type `T`, and `[K: V]` is a map whose keys are
  of the type `K` and whose values are of the type `V`. `T` may be any type, so `[[int]]` is
  an array of arrays of whole numbers.
- `type name = T where test` at the top level of a file names a type. A value passes when it
  passes `T` and the test gives `true` for it. The test names the value `it`, and `where test`
  may be left out. A narrowed type may be narrowed again, and a value of the narrower type is
  a value of the wider one.
- `type state = locked | unlocked` is a [choice](#choices).
- `?` after a type also lets `nil` through, as in `str?`.

A call with an argument that fails its type is a fault at the call. A result that fails its
type is a fault in the function. The type of every item of an array or map is tested when the
array or map passes a parameter or a result, so a value that someone changes later is tested
again at the next call.

## Conditions of a function

`where` after the result type is a test on the parameters, and `gives` is a test on the
result. Each may be left out, and each may stand on a line of its own before the body.

```assay
fn clamp(x: num, lo: num, hi: num) -> num
    where lo <= hi
    gives r: lo <= r and r <= hi
{
    when { x < lo -> lo, x > hi -> hi, else -> x }
}

print(clamp(15, 0, 10), clamp(-4, 0, 10))
```

- A call that breaks the `where` is a fault at the call, as in `clamp needs lo <= hi`. The
  check pass skips the combinations of small values that break it.
- `gives r: test` names the result `r`. A result that breaks the test is a fault in the
  function, as in `the result of clamp breaks lo <= r and r <= hi`. The test runs at each
  `return` and at the end of the body, and may read the parameters. The name `r` follows the
  rules of every name: no name that is already visible may be used for it.
- A test must be `true` or `false`.
- A function with these tests still runs as machine code when its tests pass the test for
  [native code](#native-code). Machine code that breaks a test gives up, and the interpreter
  runs the call again and raises the fault.

## The check pass

Before a program runs, the loader runs its definitions and checks them.

```mermaid
flowchart TB
  defs["run each let and fn of the top level<br/>of the file and of its modules"] ==> funs
  funs["for each function with a type on every parameter:<br/>call it with small values"]
  funs ==> checks
  checks["run each check statement"] ==> verdict{"any fault?"}
  verdict == no ==> start["start the program from a clean state"]
  verdict == yes ==> refuse["print each failing call, status 1"]
```

- A `let` and an `fn` of the top level run. A `var` and any other statement of the top level
  wait for the run, and a `var` of the top level has no value during the pass.
- A function is tried when a `let` or an `fn` of the top level defines it, it has a parameter,
  and each parameter has a type other than `any`, `fn` and `record`.
- The small values of `bool` are `false` and `true`. Of `int`: 0, 1, -1, 2, 3 and 10. Of
  `num`: 0, 1, -1, 2, 0.5 and -2.5. Of `str`: `""`, `"a"`, `"ab"`, `" "` and `"Zz9"`. Of
  `array`: `[]`, `[0]`, `[2, 1]`, `["a"]` and `["b", "a"]`. Of `map`: `[:]`, `["a": 1]` and
  `["a": 1, "b": "x"]`.
- The small values of `[T]` are the empty array and the arrays of one and of two small values
  of `T`. Those of `[K: V]` are the empty map and the maps of one and of two keys, each with
  a small value of `V`.
- The small values of a record type are the combinations of the small values of its fields,
  up to 240 spread evenly. Those of a choice are its alternatives. A named type takes the
  small values of its type and keeps those its test gives `true` for. The small values of an
  integer type with a layout also hold the least and the greatest number of its range.
- Each number that a function writes in its body joins the small values of its `int` and
  `num` parameters, with the number one below it and the number one above it. An `int`
  takes whole numbers only. Each string that a function writes joins the small values of its
  `str` parameters. So `n == 4041` in a body makes the pass try 4040, 4041 and 4042.
- A function runs on up to 240 combinations of its small values, spread evenly over all of
  them, so that each parameter takes many of its values.
- A call that ends in a fault fails the check. A call that raises a failure with `error`
  passes, since a failure is an answer a caller can catch. A call whose arguments break the
  `where` of the function is left out.
- A call that needs the world outside the program is set aside: reading input, a file, the
  clock, the environment, a random number, or a `var` of the top level. So is a call that
  takes more than 200000 calls and loop passes. `print` and the output functions of `io`
  print nothing during the pass.

`assay -c` lists each function of the file and what became of it, then each `when` arm and
each `else` of a checked function that no call reached, then the totals.

```text
sign checked with 6 calls
answer not tried, it has no parameters
same not tried, the parameter 'x' is any
load set aside, it needs the world outside the program
coverage.as:7:9: no call reached this when arm
checked 3 functions and 0 checks with 24 calls
```

`check` states a fact about the program. It stands at the top level and is skipped when the
program runs.

```assay
type nat = int where it >= 0
fn fact(n: nat) -> nat { when { n == 0 -> 1, else -> n * fact(n - 1) } }

check fact(5) == 120
check all n: nat -> fact(n + 1) == (n + 1) * fact(n)

print(fact(10))
```

- `check expression` fails unless the expression gives `true`. When the expression is an
  `==`, the error prints both sides.
- `check all a: type, b: type -> expression` fails unless the expression gives `true` for
  every combination of the small values of the types.

With the type `n: int` in place of `n: nat`, the same program does not start:

```text
fact.as:2:4: error: fact(-1) fails
    fn fact(n: int) -> nat { when { n == 0 -> 1, else -> n * fact(n - 1) } }
       ^
fact.as:2:62: error: stack overflow
    fn fact(n: int) -> nat { when { n == 0 -> 1, else -> n * fact(n - 1) } }
                                                                 ^
  in fact (fact.as:2)
  and 989 more
```

## Once

A type marked `once` after its definition holds values that must each be handed to exactly
one function that takes the type. The loader follows each value that a call or a record
literal makes and that a `let` names, on every path through its block.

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
```

- Handing the value on means passing it as an argument whose parameter has the type, or
  returning it from a function whose result has the type. Any other read of it is a load error.
- Each arm of a `when` that goes on past it must hand on the same values. An arm that
  returns, breaks or continues counts on its own.
- A value handed on inside a loop, a value that a function made inside its block reads, a
  value never handed on, one handed on twice and a `return` before it is handed on are load
  errors that name the value: `the once value m is never handed on`.
- A parameter of a `once` type is where the value ends. The function that takes it may read
  it as often as it likes, so a function such as `release` is the visible end of the value,
  and nothing runs unseen at the end of a block.

## Records

A record type names fields, each with a type. Fields stand one to a line or parted by commas.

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
print(p, u.name, p == point { x: 5, y: 2 })
```

- `point { x: 1, y: 2 }` makes a record. The values are tested in the order of the fields of
  the type, whatever order the literal gives them. A field that the literal lacks, a field
  that the type lacks and a field given twice are errors at load. A value that is not of the
  type of its field is a fault that names the field.
- `p.x` reads a field. `p.x = v` and `p.x += v` write one and test `v` against the type of the
  field, including its `where` test.
- Two records are equal when they have the same type and equal fields. A record prints as
  `point { x: 5, y: 2 }`, with strings quoted.
- A name of a record type is a type like any other, and a record is a value of the kind
  `record`. A failure that `try` catches is a record of the built in type `error`, with the
  fields `message`, `file`, `line`, `trace` and `data`.
- A record type may have a `where` test after its braces or after `big` and `little`. The
  test names the record `it`. It runs when a record is made, decoded or passed to a parameter
  of that type.
- The small values of a record type are the combinations of the small values of its fields,
  up to 240 spread evenly.

## Choices

A choice names the alternatives of a type. Without numbers, each alternative is a constant of
the file that holds the string of its name.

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

- `locked` prints as `locked`, and the type `state` holds exactly the strings `"locked"` and
  `"unlocked"`. No name may be an alternative of two choices in one file.
- `when a, b { p, q -> value }` tests each arm against the subjects in order. A pattern is a
  literal or the name of a constant, which is compared with `==`, or `any`, which matches
  everything. `else` stands for `any` for every subject. Each arm gives one pattern for each
  subject, and a subject that is no name is read once.
- When every subject has a choice or `bool` for its type, and the arms have no `else`, the
  arms must answer every combination. A combination that no arm answers is an error before
  the program starts that names it, as in `step does not answer unlocked, push`. The type of a
  subject is known when it is a parameter, a field of a record, a call of a function with a
  result type, or a `let` of one of these. With a subject of any other type the arms are
  not counted, and a `when` with no true arm is the fault it is for any `when`.

A choice with numbers gives a number to each alternative and names the type that holds the
numbers.

```assay
type kind = ping: 1 | pong: 2 | data: 3 as u8
type head = { kind: kind, length: u16 } big

print(ping, data, head.decode("\x03\x00\x09"))
print(try head.decode("\x04\x00\x09") catch e { e.data })
```

- Each alternative is a constant of the file that has its number. A number is a literal and
  may be negative. Two alternatives of one choice cannot have the same number, and a name
  cannot be an alternative of two choices.
- The word `as` and the type after it are required. The choice is that type narrowed by the
  test that `it` is the number of an alternative, so it has the layout of that type and may
  be a field of a record.
- Decoding bytes that hold no alternative fails with the data `"range"`.
- The items of an array with a size, as in `[T; n]`, cannot have a type with a test of its
  own, so a choice is not such an item type.

## Types that have a layout

`type name = bits(n) reading` defines a type of `n` bits. The reading is `unsigned`, for the
whole numbers from 0 to 2 to the power of `n`, less 1, `signed`, for those from minus 2 to the
power of `n - 1` to that power less 1, or `ieee`, for the numbers a float of 32 or 64 bits
keeps exactly, with no NaN. A whole number takes 1 to 53 bits, the most a number of the
interpreter holds exactly. Each carries a byte layout. A type that narrows another keeps its
layout, as `kind` does.

The built in types are defined this way in
[prelude.as](../src/compile/prelude.as): `u8 u16 u32 i8 i16 i32` for whole numbers, `f32`
and `f64` for floats, and `u1` to `u7` for bit fields.

```assay
type u24 = bits(24) unsigned
type i12 = bits(12) signed
print(u8.wrap(300), i12.wrap(2048), u24.wrap(-1))
```

A number that leaves the range of its type where a guard tests it is a fault, as for any
other type, so the check pass finds `fn grow(a: u8, b: u8) -> u8 { a + b }` with `grow(255,
1)`. `T.wrap(x)` gives the number of `T` that equals `x` modulo 2 to the power of the width,
for a whole number of a type of bits, and `x` rounded to the width for `ieee`.

```assay
type kind = u8 where it < 4
type header = { version: u4, flags: u4, kind: kind, length: u16, seq: u32 } big
type sample = { gain: f32 little, id: u8 } big

print(header.size, sample.size)
```

A record whose fields all have a layout has one: the fields in order, with no padding.

- Bit fields lie in a byte from the high bit down. Bit fields in a row must fill whole bytes
  and none may cross into the next byte. Otherwise the load fails and names the field after
  which a byte ends unfilled: `the byte that ends at the field 'flags' of header leaves 1 of
  its 8 bits unfilled`.
- The word `big` or `little` after the braces of a record says the byte order of its fields
  wider than a byte. A record that holds such a field must say its order, or the load fails with
  `header holds u16 length, so say big or little after its braces`. There is no default.
- A record used as a field takes the order of the record it sits in, unless it says its own,
  and a record that sits in another one needs no order of its own. One field may say its own
  order after its type, as in `gain: f32 little`. The innermost word wins.
- A record used as a field is placed inline. Its steps join the steps of the record that holds
  it, and encode, decode and the laws of the whole run those steps once.
- A field whose type lets nil through, or that has no layout, gives its record no layout.
- A type wider than a byte has no layout by itself, since it has no byte order. `u8`, `i8`
  and any record with a layout have one.
- After the type and the byte order of a field, `ro`, `wo` or `w1c` and `reset n` say how a
  device holds it. A pointer of the [memory](lib/memory.md) module follows them.

## Sizes from fields

`bytes(n)` is the type of a string of `n` bytes and `[T; n]` the type of an array of `n`
items of type `T`. In a record field, `n` is an expression over the fields before it.

```assay
use bytes

type head = { kind: u8, length: u16 } big
type frame = { head: head, body: bytes(head.length), tail: u8 }
type point = { x: i16, y: i16 }
type shape = { count: u8, points: [point; count] } big

let f = frame { head: head { kind: 1, length: 3 }, body: "abc", tail: 9 }
print(frame.size, frame.min_size, bytes.hex(frame.encode(f)))
print(try frame.decode("\x01\x00\x09abc\x07") catch e { e.data })

let s = shape { count: 2, points: [point { x: 1, y: -2 }, point { x: 3, y: 4 }] }
print(bytes.hex(shape.encode(s)), shape.decode(shape.encode(s)) == s)
```

- A size is made of names of earlier fields, `.` to reach a field of a record field, numbers,
  parentheses, unary `-` and the operators `+ - * / % & | ^ << >>`. A function call or any
  other operator is an error at load, and so is a name that is no field before the sized one.
  The bit operators work on 32 bit integers, as they do in a program.
- The size has to come to a whole number from 0 up. Anything else fails decode with the data
  `"size"`, and a value whose size differs from its field fails its type.
- A sized field has no fixed place after it, so what follows lies from the end of the sized
  field. `T.size` is `nil` for a type with a sized field and `T.min_size` is the bytes that
  lie around the sized fields.
- An array item is a type from `u8` up in whole bytes or a record with a fixed size, and has no
  test of its own. It takes the byte order of the record that holds the array, unless the field
  says its own after the closing bracket, as in `items: [u16; n] little`.
- A record with a sized field is tested when it is made, since the size of one field depends
  on the others. Changing a field later can break that relation, and `encode` then refuses the
  value.
- Decode checks each size against the bytes left before it reads or makes anything, and fails
  with the data `"size"` when they do not suffice. The text of `T.decode` must be used up
  exactly.

## Descriptions

The name of a type in an expression gives its description, a record with six fields that
cannot change.

- `T.size` is the number of bytes of the layout, or `nil` for a type without a layout of its
  own or with sizes that come from fields.
- `T.min_size` is the bytes of the fixed parts of the layout. It equals `T.size` when that is
  not `nil`.
- `T.fields` is an array of the names of the fields of a record. It is empty for other types.
- `T.wrap(x)` is described under [types that have a layout](#types-that-have-a-layout). It is a
  fault for a type not made of bits.
- `T.encode(v)` gives the bytes of `v` as a string. A value that is not of `T` is a fault.
- `T.decode(text)` gives the value that the bytes in `text` stand for. Text that is not as
  long as the layout says fails with the data `"size"`. A field that breaks its type, including
  its `where` test or a NaN in a float field, fails with the data `"range"`.
- `T.decode_at(text, at)` reads a value that starts at byte `at` of `text` and gives the array
  `[value, next]`, where `next` is the byte after it. Bytes after that value are left alone, so a
  stream of values is read by calling it again with `next`. It fails as `T.decode` does, and a
  position that is no whole number from 0 is a fault. It is the only partial decode.

```assay
use bytes

type kind = u8 where it < 4
type packet = { kind: kind, seq: u16 } big

let wire = packet.encode(packet { kind: 2, seq: 258 })
print(bytes.hex(wire), packet.decode(wire))
print(try packet.decode("\x09\x00\x01") catch e { e.data })
print(try packet.decode("\x02") catch e { e.data })
```

```assay
type frame = { size: u8, body: bytes(size) }

let stream = "\x02ab\x00\x01c"
var at = 0
for at < len(stream) {
    let [item, next] = frame.decode_at(stream, at)
    print(at, item.body)
    at = next
}
```

A name of a type cannot be the name of a variable. A parameter typed with a record type tests
its argument, so a description has no `holds`.

## Laws of a type with a layout

```mermaid
flowchart LR
  def["one description:<br/>fields, types, layout"] ==> checks["tests of each value"]
  def ==> enc["encode"]
  def ==> dec["decode"]
  enc -.-> laws{"laws, before the run"}
  dec -.-> laws
```

For every type with a layout of its own, the check pass proves two laws before the program
runs, with nothing written.

- `decode(encode(v)) == v` for each small value `v` of the type.
- `decode` of hostile text gives a value of the type or fails, and never faults. The hostile
  texts are the empty text, one byte short, one byte long, all bytes 0x00, all bytes 0xFF, and
  each encoded small value with one byte flipped, at most 240 spread evenly.

For a type with sizes from fields, the check pass also decodes a few encoded small values with
each field that a size reads set to 0, to the number of bytes left after that field, to one
more than that and to the greatest number its type holds. Each of them gives a value or fails
with `"size"`, and none reads past the end of the text.

A broken law stops the program like any check, and the error shows the value or the bytes that
broke it. A `where` test that faults on some bytes breaks the second law.

## Behaviour

`v.f(a)` calls `f(v, a)` when `v` is a record and the file has a top level `fn f` whose first
parameter has the type of the record. A field named `f` comes first. This is the only way to
attach behaviour to a type.

```assay
type point = { x: num, y: num }

fn norm(v: point, scale: num = 1) -> num { (v.x * v.x + v.y * v.y) * scale }

let a = point { x: 3, y: 4 }
print(a.norm(), a.norm(2), norm(a))
```

## Operators

From tightest to loosest:

```mermaid
flowchart TB
  unary["unary - ~"] ==> co["??"] ==> mul["* / %"] ==> add["+ -"] ==> band["&"]
  band ==> bxor["^"] ==> bor["|"] ==> shift["<< >>"] ==> cmp["< <= > >="]
  cmp ==> eq["== !="] ==> not["not"] ==> and["and"] ==> or["or"]
  or ==> assign["= += -= *= /= %="]
```

- `+ - * / %` and unary `-` need numbers. `a / b` is the IEEE quotient, so `7 / 2` is `3.5`
  and `1 / 0` is infinity. `a % b` has the sign of `a`.
- `a + b` also joins two strings, and `< <= > >=` also order two strings by bytes.
- `& | ^ << >> ~` round their operands down to 32 bit integers.
- `x == nil` is `true` when `x` is `nil`, and `a ?? b` is `b` when `a` is `nil` and `a`
  otherwise.
- `not x` needs a boolean. It takes everything up to the next `and` or `or`, so `not a == b`
  is `not (a == b)`.
- `a and b` and `a or b` need a boolean on the left and skip the right side when the left
  side decides.
- `=` assigns to a `var`, to a property or to an item. `+= -= *= /= %=` read, compute and
  assign. An assignment is an expression with the assigned value.

An operand of the wrong kind is a fault such as `cannot add nil and number`.

## Expressions

Each of these gives a value and can stand where a value is expected.

- `when { test -> value, test -> value, else -> value }` gives the value of the first arm
  whose test is `true`, or of the `else` arm, which stands last. A test must be a boolean, and
  a value is an expression or a block. The arms stand one on a line or with commas between
  them. A `when` with no true arm and no `else` is a fault.
- `when a, b { p, q -> value }` reads the subjects `a` and `b` and tests the patterns of each
  arm against them in order, as [choices](#choices) describe.
- `for x in seq { }` runs the body for each item of an array, each byte of a string or each
  key of a map. `for i, x in seq { }` also gives the index, or the key with its value for a
  map. `for i in a..b { }` counts from `a` up to `b`, and never reaches `b`.
- `for test { }` runs the body while `test` is `true`, and `for { }` runs it until a `break`.
- The value of a `for` is `nil`, or the value of the `break` that ended it.
- `try expr catch e { ... }` gives the value of the expression, or of the block when the
  expression raises a failure. `e` names the failure inside the block.
- `{ ... }` runs its statements and gives the value of the last one when that is an
  expression, and `nil` otherwise. A last statement that assigns to a property or an item
  gives `nil`.

```assay
fn grade(score: num) -> str {
    when {
        score >= 90 -> "high"
        score >= 50 -> "pass"
        else -> "low"
    }
}

var n = 27, steps = 0
for n != 1 {
    n = when { n % 2 == 0 -> n / 2, else -> 3 * n + 1 }
    steps += 1
}
let first = for i in 0..100 { when { i * i > 50 -> break i } }
print(grade(72), steps, first)
```

## Statements

- `let a = 1, b = 2` and `var a = 1` define names. A [pattern](#patterns) can stand in the
  place of a name.
- `fn name(a: type, b: type) -> type { }` defines a function under its name.
- `return expr` leaves the function and `break expr` leaves the loop with a value for it.
  Each gives `nil` when the expression is left out. `continue` starts the next pass.
- `check expr` states a fact for the check pass.
- `expr` evaluates an expression.
- A `when` that starts a statement stands as a statement. Its arms hold statements, among
  them `let`, `return`, `break` and `continue`, and it needs no true arm. Arms that are blocks
  need no commas between them.
- A `when` that is the last statement of a block gives the value of the block when that value
  is used. The body of a function is such a block, so a `when` that ends a function must have
  an arm that is true.

## Failures and faults

An error is one of two kinds.

```mermaid
flowchart LR
  failure["failure<br/>error(...), a missing file,<br/>text that is not JSON"]
  fault["fault<br/>a bad index, a wrong kind,<br/>a broken type, assert"]
  failure ==> caught["try catches it"]
  fault ==> ends["the program ends"]
```

A failure is an answer the outside world can give at any time, and a program can plan for it.
A fault is a bug in the program, and no `try` hides it. The check pass finds faults before the
run. The limits `--fuel`, `--memory` and `--depth` end a program the same way.

`error(message, data)` raises a failure. The caught value has these properties:

- `message` is the text and `data` the second argument of `error`, or the kind of a library
  failure.
- `file` and `line` say where it was raised.
- `trace` is an array of strings, one for each call that was active, innermost first.

```assay
fn parse_port(text: str) -> int {
    let n = num(text) ?? error("not a number: " + text, "bad_port")
    when { n != (n | 0) or n < 1 or n > 65535 -> { error("out of range", "bad_port") } }
    return n
}

check parse_port("8080") == 8080

let port = try parse_port("eighty") catch e { 80 }
print(port)
```

An error that nothing catches prints as `FILE:LINE:COLUMN: error: MESSAGE`, the source line
with a caret under the column, and one line for each active call.

## Native code

A function that only computes with numbers runs as machine code on x86-64 Linux. The types
say that it does, so a function with types runs faster than one without.

- The function is bound by a `let` or an `fn` of the top level, each parameter has the type
  `num` or `int`, and its body uses number literals, its parameters, its own `let` and `var`
  names, arithmetic, comparisons, `and or not`, `when`, blocks, `return`, `for` over a range,
  `for` with a test, `break`, `continue` and calls to functions of the same kind.
- Any other function is interpreted. Both ways give the same result for every input.
- `assay -d` marks such a function with `native`, and `--no-native` interprets everything.

```assay
fn fib(n: int) -> int { when { n < 2 -> n, else -> fib(n - 1) + fib(n - 2) } }

print(fib(30))
```

## Fixed code

`fixed fn name(...) { }` defines a function that the loader proves allocates nothing. It runs
in the interpreter as any function does, and `assay build` writes it as Mettle.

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

print(crc8(0, 1))
```

- Each parameter and the result has the type `num`, `int`, `bool`, a type of bits or a type
  that narrows one. A fixed function may give nothing.
- Its body uses literals of numbers and booleans, its parameters, its own `let` and `var`
  names, the constants of the top level that hold numbers or booleans, arithmetic, bits,
  comparisons, `and or not`, `when`, blocks, `return`, `for` over a range, `for` with a test,
  `break`, `continue`, `where`, `gives`, `T.wrap` and calls to fixed functions.
- A string, an array, a map, a record, a function made inside it, a `spawn`, a read of a `var`
  of the top level and a call of a function that is not fixed are load errors:
  `the fixed function label makes an array, and fixed code allocates nothing`.

`assay build` takes a program whose functions are all fixed and whose top level holds only
types, fixed functions, constants and `var` names of numbers and booleans, loops, `when`,
calls, `print` of numbers, booleans and strings, and `assert` with a string. The built
program prints numbers as the interpreter does, and a test that fails in it prints the place
and the message and exits with 1.

```text
assay build --target riscv64-linux -o crc crc.as
qemu-riscv64 ./crc
```

## Tasks and channels

`spawn f(args)` starts the call as a task on another thread and gives a task value at once.
`f` is the name of a function that a `let` or an `fn` of the top level binds.

```mermaid
flowchart LR
  program["program<br/>definitions and variables"] == "arguments, copied" ==> task
  task["task<br/>definitions only"] == "result, copied" ==> program
  program <== "messages, copied" ==> channel
  task <== "messages, copied" ==> channel
```

- A task has its own values. Arguments, results and messages are copied, so no value is
  visible to two tasks. Numbers, strings, booleans, nil, arrays, maps, channels and task
  values and records can cross. Sending a function or a description of a type is a fault.
- A task sees every `let` and `fn` of the top level and no `var` of it. Reading a top level
  `var` in a task is a fault. A top level `let` whose value reaches the world outside, such as
  a file or a random number, runs only in the program and has no value in a task, and reading
  it in a task is a fault: `'r' has no value in a task`.
- `t.wait()` gives the result of the call, and `t.done()` says whether it has ended. A failure
  in the task comes out of `wait` and `try` catches it. A fault in the task is a fault at
  `wait`.
- When the program ends it waits for the tasks that still run, and prints a fault that no
  `wait` took.
- `channel(capacity)` makes a channel. `ch.send(v)` waits while the channel is full. With
  capacity 0, the value when left out, a send waits for a receive.
- `ch.receive()` waits for a value. On a channel that is closed and empty it raises a failure
  with the data `"closed"`.
- `ch.close()` closes the channel. A send on a closed channel is a fault.
- `for v in ch { }` takes values until the channel is closed and empty, and `len(ch)` is the
  number of values that wait.

```assay
fn square(n: int) -> int { n * n }

fn feed(out: any, count: int) -> nil {
    for i in 0..count { out.send(i) }
    out.close()
}

let squares = [1, 2, 3].map(fn (n) { spawn square(n) })
print(squares.map(fn (t) { t.wait() }))

let numbers = channel(4)
let feeder = spawn feed(numbers, 5)
var total = 0
for v in numbers { total += v }
feeder.wait()
print(total)
```

## Modules

A file is a namespace. `use name` gives a built in module when `name` is one of the
[library](lib/README.md). Those modules are inside the `assay` binary, so a program needs no
other file to use them. Any other name is a file: `use a.b` reads `a/b.as` from the folder of
the main file of the program and binds `b`. No search path, variable or folder of packages takes
part, so each file has one name.

- Each `use` stands at the top of the file, before any other statement.
- `pub` before `fn`, `let`, `static`, `lazy`, `macro` or `type` makes the name visible to a
  file that uses this one. A
  `var` cannot be `pub`, so only its own file changes it. The alternatives of a `pub` choice
  are `pub`, and so are the methods of a `pub` record that are `pub` functions.
- A name from another file is always written with the name of that file in front:
  `shapes.area(3, 4)`, `p: shapes.point`, `shapes.point { x: 1, y: 2 }`. The name a `use`
  binds is no value and cannot be defined again in the file.
- A file runs once, at its first `use`, before the statements after that `use`.
- A file `a/b.as` may have a description `a/b.asd` beside it. The description holds `type`
  statements and the first lines of functions, `fn` or `fixed fn` up to the body, with any
  `where` and `gives`. It alone says what other files see: each name it gives is `pub`, a `pub`
  that it does not give is a load error, and the file must define each name it gives with the
  same text, spaces and comments aside: `area differs from geo/shapes.asd, which says fn
  area(w: num, h: num) -> num`.
- Two files that use each other are a load error that names the cycle.

```text
# geo/shapes.as
pub fn area(w: num, h: num) -> num { w * h }
pub fn square(w: num) -> num { area(w, w) }

# main.as
use geo.shapes
print(shapes.square(3))
```

```text
# geo/shapes.asd
fn area(w: num, h: num) -> num
fn square(w: num) -> num

# geo/shapes.as
fn area(w: num, h: num) -> num { w * h }
fn square(w: num) -> num { area(w, w) }
```

## Macros

`macro name(a, b) { body }` defines a function that runs while the program loads. A call of it
gets the source text of each of its arguments as a `str`, and gives a `str` of Assay code. That
code takes the place of the call before the types of the file are read, so it can define
functions and types that the rest of the file uses.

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

print(shown(1 + 2), point_y(point { x: 3, y: 4 }))
```

- A macro stands at the top level of a file. Its parameters and its result are `str`, written
  or left out.
- A macro touches nothing, as a `static` does, and neither does anything it calls. It may read
  the types of its file, so `T.fields` and `T.size` work at load.
- A call of a macro that stands as a statement may give several statements, and they join the
  block around the call. A call inside an expression gives one expression, or a block whose
  last expression is its value.
- The code a macro gives may call macros, and those run in turn, 16 rounds at most. It may not
  define a macro.
- A fault while a macro runs, and an error in the code it gave, stop the program before it
  starts. An error in the code a macro gave points at the call.
- Inside a macro and the functions it calls, a call of a macro is a call of a plain function
  that gives text. The check pass does not try macros.

## Format

`assay -f FILE` prints the file with its spaces set by the rules below. It keeps every token,
every comment and every line break, so each line holds what its author put on it.

- A line inside a bracket stands four spaces deeper than the line that opened the bracket. A
  line that starts with the closing bracket stands level with that line.
- A line that goes on with the statement or the item of the line before stands four spaces
  deeper, unless it starts with `{`.
- One space follows `,`, `;` and `:` and stands on each side of a binary operator, `=` and
  `->`. One space stands inside `{ }`, also when the braces are empty.
- No space stands inside `( )` and `[ ]`, around `.` and `..`, between a function and the
  `(` of its call, between a value and the `[` of its index, after a unary `-` or `~`, or
  before the `?` of a type. `- -a` keeps its space.
- No line ends with a space, no two blank lines follow each other, no blank line starts or
  ends the file, and the file ends with one line break.
- A comment keeps its text. One space parts it from the code on its line.
- A string keeps its text, and so does a value inside it.

```text
fn   add(a:num,b:num)->num{a+b}
for i in 0 .. 3{total+=add(i,- 1)}
```

`assay -f` prints these two lines as:

```text
fn add(a: num, b: num) -> num { a + b }
for i in 0..3 { total += add(i, -1) }
```

A file with a syntax error is reported and stays as it is, and the exit status is 1.

## Limits

A call takes at most 254 arguments. Calls nest at most 200000 deep and the value stack holds
at most 1048576 values. Source nests at most 200 brackets deep.
