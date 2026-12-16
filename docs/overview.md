# Assay types and semantics

Assay is a small strict scripting language. Every value carries its kind at run time, and a
type is a test on values. The loader proves the tests it can, then calls every typed function
on small values before the first line of the program runs. A program that fails any of this
does not start. The interpreter is written in Mettle and builds to one static binary.

The [reference](reference.md) holds every rule in full.

## How a program starts

```mermaid
flowchart LR
  parse["parse"] ==> uses["load every<br/>used file"] ==> macros["expand<br/>macros"]
  macros ==> typing["typing<br/>types, tests,<br/>layouts"]
  typing ==> infer["infer<br/>kinds, cases,<br/>once values"]
  infer ==> touch["touch<br/>effects"] ==> compile["bytecode"] ==> check["check pass"]
  check ==> run["run"]
```

Each stage before the run can refuse the program. A refused program prints every error with
its file, line and column, exits with status 1, and has printed and written nothing.

## Values

- `nil`, `true` and `false`.
- A number is a 64 bit float. `int` is a number with no fraction, exact up to 2^53. The bit
  operators work on 32 bit integers, and `1 / 0` is infinity.
- A string is a row of bytes that never changes. `s[i]` is byte `i` as a number.
- Arrays, maps and records can change and are passed by reference. A map keeps its entries in
  insertion order.
- A function is a closure. It captures names by reference, and each pass of a loop has its
  own names.
- Tasks and channels are values as well.

Numbers, strings, arrays, maps and records compare by value, and a record equals only a record
of the same type. Everything else compares by identity. No operator converts a value to another
kind: `"a" + 1` is an error, and a condition must be `true` or `false`.

## Names and control

`let` binds a constant and `var` a variable. Scope follows blocks. A name may never be defined
where a name of the same spelling is visible, so nothing is ever shadowed, parameters
included. A local that is never read and a `var` that is never assigned are load errors. A
function may name a definition further down its file, and reading that name before its
definition has run is a fault.

`when`, `for`, `try` and blocks are expressions.

- `when { test -> value, else -> value }` gives the value of the first true arm.
- `when a, b { p, q -> value }` matches patterns against the subjects.
- `for x in seq { }`, `for test { }` and `for { }` loop, and `break value` gives the loop a
  value.
- `try expr catch e { }` catches a failure.

There is no `if` or `while`, and the loader says what to write in their place.

## Type syntax

```text
type      = "num" | "int" | "str" | "bool" | "array" | "map" | "record" | "fn" | "nil" | "any"
          | name | module "." name | "[" type "]" | "[" type ":" type "]" | type "?"
typedef   = ["pub"] "type" name "=" body
body      = choice | bits | (type | record) ["where" test] ["once"]
choice    = alt {"|" alt} ["as" type]
alt       = name [":" number] | name "(" type ")"
bits      = "bits(" n ")" ("unsigned" | "signed" | "ieee")
record    = "{" field {"," field} "}" ["big" | "little"]
field     = name ":" (type | "bytes(" size ")" | "[" type ";" size "]")
            ["big" | "little"] ["ro" | "wo" | "w1c"] ["reset" number]
function  = ["pub"] ["fixed"] "fn" name "(" [param {"," param}] ")" "->" type
            ["where" test] ["gives" name ":" test] block
param     = name ":" type ["=" value]
```

## What a type means

- A type is a set of values: a test of kind plus every `where` test on the way down. A narrowed
  type is a subset, so a value of `nat` passes `int`.
- Narrowed types are structural. Any whole number from 0 up is a `nat`, with no constructor.
  Record types are nominal. A record passes only the type it was made with, whatever its
  fields.
- Types stand only on parameters, results and record fields. A `let` takes no type. A named
  function at the top level must type every parameter and its result, and a nested or
  anonymous function may leave them out.
- Tests run where a value crosses a boundary: each argument at the call, the result at each
  `return`, a field at each write, a record when it is made or decoded. An array or map is
  tested item by item each time it crosses, so a change made between two calls is caught at
  the next one.
- The loader works out the kind of each expression where it is certain. A test it proves is
  not run again, and a fault it proves is a load error.
- `where` after a function's result type is a precondition, and `gives r: test` is a
  postcondition on the result `r`.
- A choice is a closed set of constants. A plain alternative holds its own name as a string,
  and `as u8` gives each alternative a number and a byte layout. An alternative such as
  `ok(packet)` carries a value that `ok(p)` binds in a `when`, and `T.name(v)` gives the name of
  the alternative that `v` is. A `when` over choices and booleans with no `else` must answer
  every combination.
- `once` makes a type linear. Each value that a call or a record literal makes and a `let`
  names must go to exactly one parameter of that type, or be returned as that type, on every
  path through its block. The parameter that takes the value is where it ends.
- `bits(n)` types and records made of them have a byte layout with no padding. A record with
  a field wider than a byte must say `big` or `little`, and a field may take its size from the
  fields before it. The name of such a type is a value with `size`, `fields`, `wrap`, `encode`,
  `decode` and `decode_at`. Decoding bad bytes fails with `"size"` or `"range"` and never
  faults.

```assay
type cents = int where it >= 0
type tier = basic | gold
type order = { total: cents, tier: tier }

fn discount(o: order) -> cents
    gives r: r <= o.total
{
    when o.tier {
        basic -> 0
        gold -> (o.total - o.total % 10) / 10
    }
}

check discount(order { total: 250, tier: gold }) == 25

print(discount(order { total: 250, tier: gold }), discount(order { total: 99, tier: basic }))
```

```output
25 0
```

With the `basic` arm removed, the loader refuses the program:

```text
disc.as:8:5: error: discount does not answer basic
   │
 8 │     when o.tier {
   │     ^^^^^^^^^^^
```

With `gold -> o.total / 10`, the check pass finds an order whose discount has a fraction:

```text
disc.as:5:1: error: the result of discount must be cents, not 0.1
   │
 5 │ fn discount(o: order) -> cents
   │ ^
   │
    the check pass called discount(order { total: 1, tier: "gold" }) before the program started
  in discount (disc.as:5)
```

A `once` value that one arm forgets is refused the same way:

```text
type cents = int where it >= 0
type hold = cents once

fn authorize(amount: cents) -> hold { amount }
fn capture(h: hold) -> cents { h }
fn release(h: hold) -> nil { }

fn charge(total: cents, coupon: cents) -> cents {
    let h = authorize(total)
    when {
        coupon >= total -> 0
        else -> capture(h) - coupon
    }
}
```

```text
hold.as:10:5: error: this when hands the once value h on in some arms only
    │
 10 │     when {
    │     ^^^^
 11 │         coupon >= total -> 0
    │         ------ h is not handed on here
```

## The check pass

The check pass runs on the same machine as the program, after the bytecode is built.

```mermaid
flowchart TB
  defs["run each top level let and fn<br/>of every file"] ==> calls
  calls["call each typed function<br/>on combinations of small values"] ==> laws
  laws["test the laws of each type<br/>with a layout"] ==> checks
  checks["run each check and check all"] ==> verdict{"any fault?"}
  verdict == no ==> clean["clear the globals,<br/>run the program from the start"]
  verdict == yes ==> refuse["print each failing call,<br/>status 1"]
```

- A function is tried when every parameter has a type other than `fn` and `record`.
- The small values of `int` are 0, 1, -1, 2, 3 and 10, and those of `num` are 0, 1, -1, 2,
  0.5 and -2.5. Those of `any` are nil, `false`, `true`, 0, 1, -1, 0.5, `""`, `"a"`, `[]`,
  `[0]`, `[:]` and `["a": 0]`.
  Strings, arrays, maps, choices and booleans have their own short lists. A narrowed type
  keeps the values its test accepts, and a bit type adds its least and greatest number.
- Each number literal in a function's body joins the small values of its numeric parameters,
  with the numbers one below and one above it. Each string literal joins those of its string
  parameters.
- A function runs on at most 240 combinations, visited with a stride that shares no factor
  with their count, so every parameter varies from call to call.
- A call that ends in a fault refuses the program. A failure raised with `error` passes, since
  a caller can catch it. A call that breaks the function's `where` is left out. A call that
  needs the outside world, such as a file, the clock or a top level `var`, is set aside, and
  so is one that takes more than 200000 steps. `print` does nothing during the pass.
- `check expr` must be true. `check all x: T, y: U -> expr` must be true for every
  combination of small values of `T` and `U`.
- A type with a layout must satisfy `decode(encode(v)) == v` for its small values, and
  `decode` of hostile bytes must give a value or fail without a fault. Nobody writes these
  checks.
- `assay -c` prints what became of each function and each `when` arm that no call reached.

The pass is bounded exhaustive testing. A program it accepts has no fault on the values it
tried.

## Effects

`touch` finds what each top level definition reaches, directly or through any chain of calls:
a top level `var`, a library function that reaches the outside world, or `spawn`. Library
functions carry one of four effects: none, output, world and task. User functions carry no
annotation, since the loader works their effects out.

- `static name = value` is made once at load, and `lazy name = value` at its first read.
  Both must touch nothing, so the time they are made cannot be seen.
- A macro must touch nothing as well.
- `fixed fn` must allocate nothing. Its body may use numbers, booleans, bit types, `when`,
  loops and calls to other fixed functions. `assay build` compiles a program of fixed
  functions to a native binary through Mettle, for any target Mettle has.

```text
var count = 0

fn bump() -> int {
    count += 1
    return count
}

static n = bump()
```

```text
bump.as:8:8: error: the static n reads the var count through bump, and a static touches nothing
   │
 1 │ var count = 0
   │     ----- count is a var
   ┆
 8 │ static n = bump()
   │        ^
```

## Errors

```mermaid
flowchart LR
  failure["failure<br/>error(...), a missing file,<br/>bytes that do not decode"]
  failure ==> caught["try catches it"]
  fault["fault<br/>a bad index, a broken type,<br/>a failed assert"] ==> ends["the program ends"]
  limit["limit<br/>--fuel, --memory, --depth"] ==> ends
```

A failure is an answer from the outside world that a program can plan for, and `try` catches
it as a record with `message`, `data`, `file`, `line` and `trace`. A fault is a bug in the
program, and no `try` hides it. The check pass exists to find faults before the run.

## Tasks

`spawn f(args)` runs a top level function on a thread of a pool and gives a task value.

- A task has its own machine and heap. It loads the program again and runs its top level
  definitions, as the check pass does.
- Arguments, results and messages are copied, so no value is ever visible to two tasks.
- A task cannot read a top level `var`. A top level `let` whose value came from the outside
  world has no value in a task.
- `t.wait()` gives the result. A failure in the task comes out of `wait` as a failure, and a
  fault as a fault.
- `channel(n)` holds up to `n` values. A send waits while it is full, and a receive on a closed
  and empty channel fails with `"closed"`.

## Memory

A tracing collector frees what no name can reach. `gc.region(f)` calls `f` and frees
everything `f` made except its result when it returns. A value made in the region and still
held from outside is a fault. `memory.at(T, address)` lays a record type over simulated
memory. A read of a `wo` field and a write of a `ro` field are faults, and writing a 1 bit to a
`w1c` field clears that bit.

## Modules

A file is a namespace. `use a.b` loads `a/b.as` beside the main file and binds `b`, and each
file runs once, at its first `use`. A name from another file is always written with that
file's name in front. `pub` exports a name, and a `var` cannot be exported. A file may have a
description `a/b.asd` beside it that lists its types and signatures, and the file must define
each one with the same text. Two files that use each other are a load error.

## Macros

A macro runs at load. It takes the source text of its arguments as strings and gives Assay
code as a string, which replaces the call before typing, so it can define types and functions
the rest of the file uses. Macros touch nothing and expand for at most 16 rounds.

## Execution

A value is one 64 bit word: a float, or a NaN whose upper bits tag nil, a boolean, a string, an
object, a map, a function or a built in. Bytecode runs on a stack machine with fused
instructions and inline caches for properties. On x86-64 Linux, a function that only computes
on `num` and `int` runs as machine code. Where the interpreter would raise an error, the machine
code gives up and the interpreter runs the call again from its start, so both give the same
result. A Mettle program can run Assay inside itself, as [embedding](embedding.md) shows.
