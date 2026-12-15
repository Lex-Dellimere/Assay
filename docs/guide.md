# Guide

This page takes you from a first program to tasks and the library. The
[reference](reference.md) holds every rule in full.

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

A program is a file that ends in `.as`. A statement ends with its line. `#` starts a comment.

## Names

`let` names a value for good. `var` names a value that an assignment can change.

```assay
let limit = 10
var count = 0
count += 1
print("{count} of {limit}")
```

A string holds the text of any expression between `{` and `}`. Write `\{` for a brace.

No name can be defined where the same name is already visible, in any block or function of
the file. A name defined inside a function has to be read somewhere, and a `var` has to be
assigned again somewhere. Each of these is an error before the program starts.

## Values

- `nil`, `true` and `false`.
- Numbers such as `42` and `3.5`. While a program runs, every number is held as a 64 bit
  float, and a whole number is exact up to 9007199254740992. A type such as `u8`, `i16` or
  `u4` says the range a value must keep and the exact bits it takes in a layout. The value
  itself is still held as a float.
- Strings such as `"text"`.
- Arrays such as `[1, 2, 3]`.
- Maps such as `["tea": 4, "rice": 12]`. The empty map is `[:]`.
- Functions.

```assay
let prices = ["tea": 4, "rice": 12]
let names = prices.keys()

print(len(names), names[0], prices["tea"])
print(prices["salt"] ?? 0)
print([1, 2] == [1, 2])
```

A map gives `nil` for a key it lacks, and `a ?? b` is `b` when `a` is `nil`. An index past
the end of an array is a fault. Arrays and maps are equal when what they hold is equal.

## Functions

```assay
fn area(w: num, h: num) -> num { w * h }

fn greet(name: str, mark: str = "!") -> str { "hello {name}{mark}" }

print(area(3, 4))
print(greet("ann"), greet("bob", "?"))
print([1, 2, 3].map(fn (x) { x * 2 }))
```

The value of a function is the last expression of its body, and `return value` leaves early.
A call passes exactly the arguments the function names, less those with a default. A function
without a name is a value you can pass.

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

var total = 0
for i in 0..5 { total += i }
print(total)

for total > 3 { total -= 3 }
print(total)
```

A test must be `true` or `false`. A number or `nil` in its place is a fault. `for x in xs`
visits an array, the bytes of a string or the keys of a map. `for i in a..b` counts from `a`
up to `b` and stops before it. `for test { }` repeats while the test holds.

## Saying what a function takes

A type after a parameter says what the function accepts, and a type after `->` says what it
gives back. The kinds are `num`, `int`, `str`, `bool`, `array`, `map`, `fn` and `any`, and
`int?` also lets `nil` through. `type` gives a name to a kind with a condition on it.

```assay
type nat = int where it >= 0

fn fact(n: nat) -> nat {
    when {
        n == 0 -> 1
        else -> n * fact(n - 1)
    }
}

check fact(5) == 120
check all n: nat -> fact(n + 1) == (n + 1) * fact(n)

print(fact(10))
```

`check` states a fact about the program. `check all` states one for every small value of its
types.

## What happens before the program runs

```mermaid
flowchart LR
  load["load<br/>syntax, names, kinds"]
  check["check<br/>each function on small values,<br/>each check"]
  load ==> check ==> run["run"]
  load -. error .-> stop["the program does not start"]
  check -. error .-> stop
```

The loader calls every function whose parameters all have types, with small values of those
types: 0, 1, -1, 2, 3 and 10 for `int`, the empty array and a few short ones for `array`, and
so on. A call that ends in a fault stops the program from starting, and the error shows the
call.

This program is wrong for the empty array:

```text
fn half(xs: array) -> num { xs[0] / 2 }

print(half([8, 2]))
```

```text
half.as:1:4: error: half([]) fails
    fn half(xs: array) -> num { xs[0] / 2 }
       ^
half.as:1:31: error: index 0 is out of range (it is empty)
    fn half(xs: array) -> num { xs[0] / 2 }
                                  ^
  in half (half.as:1)
```

It never printed 4. The fix is to say what the function needs:

```assay
type filled = array where len(it) > 0 and it.all(fn (x) { type(x) == "number" })

fn half(xs: filled) -> num { xs[0] / 2 }

print(half([8, 2]))
```

A function with no types on its parameters is not tried, so its mistakes show only when that
line runs. `assay -c file.as` runs the load and the check and prints how many functions it
tried.

## Describing data

A record type names its fields and their types. A record is made with the name of its type.

```assay
type point = { x: num, y: num }

let p = point { x: 1, y: 2 }
p.x = 5
print(p, p == point { x: 5, y: 2 })
```

A field that is missing, extra or of the wrong type is an error that names the field. A
function written beside the type becomes a method of it when its first parameter has the type of
the record.

```assay
type point = { x: num, y: num }

fn norm(v: point) -> num { v.x * v.x + v.y * v.y }

print(point { x: 3, y: 4 }.norm())
```

The types `u8 u16 u32 i8 i16 i32 f32 f64` and the bit fields `u1` to `u7` also say how a value
lies in bytes. A record of such types has a layout, and the word `big` or `little` after its
braces says the byte order.

```assay
let bytes = import "bytes"

type kind = u8 where it < 4
type header = { version: u4, flags: u4, kind: kind, length: u16 } big

let wire = header.encode(header { version: 1, flags: 0, kind: 2, length: 300 })
print(header.size, bytes.hex(wire))
print(header.decode(wire))
```

The name of a type in an expression gives its description. `header.size` is the number of bytes,
`header.fields` lists the names of the fields, and `header.encode` and `header.decode` turn
values into bytes and back. Bytes of the wrong size fail with the data `"size"`, and a field that
breaks its type fails with the data `"range"`.

A record may be a field of another record. Its bytes lie inline, and it takes the byte order of
the record that holds it unless it says its own. A choice gives a number to each alternative and
may be a field too. It lies in bytes as the type after `as`, and a number that is no alternative
fails to decode with the data `"range"`.

```assay
let bytes = import "bytes"

type kind = ping: 1 | pong: 2 | data: 3 as u8
type head = { kind: kind, length: u16 }
type message = { head: head, body: bytes(head.length), tail: u8 } big

let m = message { head: head { kind: data, length: 3 }, body: "abc", tail: 7 }
print(message.size, message.min_size, bytes.hex(message.encode(m)))
print(try message.decode("\x03\x00\x05abc\x07") catch e { e.data })
```

`bytes(head.length)` is a string whose size comes from a field before it, and `[point; count]`
is an array of that many items. Such a type has no fixed size, so `message.size` is `nil` and
`message.min_size` is the bytes around the sized fields. Decode checks every size against the
bytes left and fails with the data `"size"` before it reads anything. The laws try lengths of 0, the bytes left, one more than that and the greatest
number the length field holds.

`T.decode_at(text, at)` reads one value that starts at byte `at` and gives `[value, next]`, so a
stream of values is read by calling it again with `next`.

```assay
type item = { size: u8, body: bytes(size) }

let stream = "\x02ab\x00\x01c"
var at = 0
for at < len(stream) {
    let [one, next] = item.decode_at(stream, at)
    print(at, one.body)
    at = next
}
```

```mermaid
flowchart LR
  desc["type header = { ... } big"] ==> check["tests of each value"]
  desc ==> enc["header.encode"]
  desc ==> dec["header.decode"]
  desc ==> laws["laws proved before the run"]
```

Before the program runs, the check pass proves for each type with a layout that
`decode(encode(v)) == v` on small values, and that `decode` of hostile bytes gives a value of the
type or fails and never faults. The [packet example](../examples/packet.as) puts a header, a
message kind and a method together, and the [frame example](../examples/frame.as) reads three
frames of a protocol from one string, each with a sync byte, a header, a body, and a crc that a
`where` test on the frame checks.

## Errors

An error is one of two kinds.

- A fault is a mistake in the program: a bad index, a value of the wrong kind, a broken type.
  It ends the program, and the check pass exists to find it first.
- A failure is a refusal by the outside world: a missing file, text that is not JSON. `try`
  catches it.

```assay
let fs = import "fs"

let text = try fs.read("/no/such/file") catch e { "" }
print(len(text))

fn port_of(given: str) -> int {
    let n = num(given) ?? error("not a number: {given}", "bad_port")
    when { n < 1 or n > 65535 -> { error("out of range", "bad_port") } }
    return n
}

print(try port_of("eighty") catch e { e.data })
```

`error(message, data)` raises a failure of your own. The caught value has `message`, `data`,
`file`, `line` and `trace`.

An error message names the file, the line and the column, and a misspelled name comes with
the closest known one:

```text
total.as:7:7: error: unknown name 'totl', did you mean 'total'?
    print(totl([1, 2, 3]))
          ^
```

## Arrays, maps and strings

```assay
let words = "the cat and the hat".split(" ")
let counts = [:]
for w in words { counts[w] = (counts[w] ?? 0) + 1 }

let [first, ...others] = words
print(first, len(others))
print(counts["the"], counts.keys().join(","))
print(words.filter(fn (w) { len(w) == 3 }).map(fn (w) { w.upper() }))
print("  padded ".trim().replace("pad", "load"))
```

`let [a, ...rest] = xs` and `let { x, y } = point` take a value apart. The pages for
[string](lib/string.md), [array](lib/array.md) and [map](lib/map.md) list every method.

## Tasks and channels

`spawn f(args)` runs a call on another thread and gives a task at once. `wait` gives its
result. A task gets copies of its arguments and sees the definitions of the program, never
its variables, so two tasks cannot change the same value.

```assay
fn square(n: int) -> int { n * n }

fn feed(out: any, count: int) -> nil {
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

A channel carries values between tasks. `send` waits while it is full, and `for v in ch`
takes values until it is closed.

## The library

`import "name"` gives a module that is inside the binary. Nothing else has to be installed.

```assay
let math = import "math", json = import "json", regex = import "regex"

print(math.sqrt(16), math.max(3, 7))
print(json.parse("[1, \{\"a\": true}]")[1]["a"])
print(regex.replace("\\d+", "room 12, floor 3", "N"))
```

The [library page](lib/README.md) lists every module. Files, the clock, the terminal, the
network and other programs are there, with `csv`, `url`, `hash` and more.

Any other name is a file of your own, relative to the file that imports it. The value of an
import is the value of the last line of that file.

```text
# shapes.as
fn area(w: num, h: num) -> num { w * h }
new nil { area: area }

# main.as
let shapes = import "shapes"
print(shapes.area(3, 4))
```

## Speed

A function whose parameters are all `num` or `int`, and whose body only computes with
numbers, runs as machine code. Nothing has to be asked for. `assay -d file.as` marks such a
function with `native`.

## The command line

- `assay file.as` checks the program, then runs it.
- `assay -c file.as` checks it and does not run it.
- `assay -f file.as` prints it with its spaces set by fixed rules, and `-f -w` writes it back.
- `assay -i` reads lines and runs each one.
- `assay -e 'print(1 + 1)'` runs code from the command line.
- `assay -h` lists the rest.
