# Assay reference

## Files

A file holds layouts, definitions and lines that run. A line break ends a line, and a block is
indented with spaces under the line that opens it. A comment runs from `#` to the end of its
line. Names use small letters, digits and `_`.

```assay
mtu = 1500 bytes

half(x) = x / 2

print half(mtu)
```

A name bound outside every definition to a number known before the run is a constant, and
every definition can read it. `print` writes its values on one line with a space between
them. A number prints in decimal, the answer of a test prints `yes` or `no`, and bits print
as hex digits.

## Values

There are three kinds of value. Assay finds the kind of each name from its use.

- A number is a whole number from -9223372036854775807 to 9223372036854775806. Arithmetic
  gives the exact result, and Assay refuses a program in which some value could leave that
  range.
- The answer of a test is `yes` or `no`.
- A run of bits has a length in bits. `"text"` is the bytes of the text, and `hex "45 00 ff"`
  is the bytes written as hex digits.

Numbers are written `1500`, `0x0800`, `0b1010` and `10.0.0.1`, and `_` may sit between digits.
`N bytes` is `N * 8`, so sizes are always counted in bits: `20 bytes` is 160.

## Operators

From the tightest to the loosest:

- `-x` and `~x`
- `*`, `/`, `mod`, `<<`, `>>`, `&`
- `+`, `-`, `|`, `^`
- `x wrap N` and `x clamp LO..HI`
- one comparison: `=`, `/=`, `<`, `<=`, `>`, `>=`
- `not`
- `and`
- `or`

`/` rounds down, and `/` and `mod` take a left side that is at least 0 and a right side that
is at least 1. A shift moves by 0 to 62 bits. `x wrap N` is `x mod 2^N` for N from 1 to 62.
`x clamp LO..HI` is LO when x is below LO, HI when x is above HI, and x otherwise. `and` and
`or` read their right side only when the left side leaves the answer open.

`=` between two values is a test. `name = value` at the start of a line binds the name, and a
later line can bind it again.

## Definitions

```assay
mix(a, b) =
    low = a & 0xff
    high = (b & 0xff) << 8
    high | low
```

The value of a definition is its last line. `return VALUE` leaves early. A definition does
not call itself.

A definition takes no types. Each call is checked with what is known of its values at that
call, so one definition serves numbers of any size:

```assay
double(x) = x + x
print double(100), double(100000), double(-7)
```

## where

`where` lines are the first lines of a definition. Each states a test that the values given
must pass.

```assay
half(n) =
    where n >= 0 and n <= 100
    where n mod 2 = 0
    n / 2
```

- Assay checks the body for every value the lines allow.
- A call from Assay code must pass the lines with what is known at the call, or the program
  is refused.
- In the build the definition is an exported Mettle function that tests the lines when it is
  entered. A call that Assay proved skips those tests.

A run of bits given from outside is a whole count of bytes.

## Tables

A table is the one way to choose. Rows are tried from the top, and the first row that fits
gives the value.

```assay
class(port) =
    where port >= 0 and port <= 65535
    table port
        0..1023      -> 1
        1024..49151  -> 2
        otherwise    -> 3
```

- After `table VALUE`, the left side of a row is a value, a range `LO..HI`, a layout such as
  `ipv4(p)`, or `otherwise`.
- After `table` alone, the left side of a row is a test. `a and b` on the left is two tests.
- The right side of a row is a value on the same line, or an indented block.
- A table can stand as the value of a name: `kind = table a`, with the rows under it.
- `nothing` is a right side that does no work, for a table whose rows return or bind.
- `otherwise` is the last row. A table with no `otherwise` must cover every value, and Assay
  names a value that no row takes:

```text
no_row.as:3:5: error: this table has no row for some values, add the rows or an otherwise row
   │
 3 │     table n
   │     ^^^^^^^
   │
    no row takes the value when it is 3
```

## Loops

Every loop runs a count of passes that is known before it starts.

```assay
total(n) =
    where n >= 0 and n <= 1000
    sum = 0
    for i in 1..n
        sum = sum + i
    sum
```

- `for i in A..B` runs with i from A to B, both included.
- `repeat N` runs N times.
- `for piece in BITS by WIDTH` runs over the pieces of a run of bits, each a number of WIDTH
  bits. A width above 8 names the byte order: `by 16 big` or `by 16 little`. The length of the
  bits must be known to be a multiple of the width.

A name that changes on every pass needs a bound that Assay can find. A name that only gains
or only loses a bounded amount on each pass has one. Otherwise write `wrap` or `clamp`
inside the loop.

## Layouts

A layout describes bits once. The line after the name gives one field: its name, its width in
bits, an optional unit, and an optional rule.

```assay
layout ipv4 big
    version    4               = 4
    ihl        4 of 4 bytes    >= 20 bytes
    tos        8
    length     16 of bytes     >= ihl
    id         16
    flags      3
    fragment   13 of 8 bytes
    ttl        8
    protocol   8
    checksum   16
    source     32
    target     32
    options    ihl - 20 bytes
    payload    length - ihl
    header = version..options
```

- `big` numbers the bits from the highest bit of the first byte, as RFCs draw them. `little`
  numbers them from the lowest bit of the first byte, as datasheets draw registers.
- A width is a number, or an expression over number fields that come before it. A field of at
  most 62 bits with a fixed width is a number. Any other field is a run of bits.
- `of UNIT` says that the field counts units of that many bits. The program sees the count
  times the unit, so `ihl` above is a size in bits and `ihl >= 20 bytes` compares like with
  like.
- A rule is a comparison with the field on its left, or `in LO..HI`. It reads its own field
  and number fields before it.
- `NAME = FIRST..LAST` names the bits from one field through another.
- A `where TEST` line under the fields states a rule over several fields. `this` in a layout
  is the whole run of bits that is read.

A table row reads bits through a layout:

```assay
hops(packet) =
    where len(packet) <= 1500 bytes
    table packet
        ipv4(p) -> p.ttl
        otherwise -> 0
```

The row fits when the bits are long enough for every field, every rule holds and no width is
below 0. Inside the row `p.FIELD` reads a field. There is no other way to index bits, so a
read cannot leave its bits.

## A table row on a number

A table row reads a number through a layout the same way it reads bits. Every field of the
layout is then a number of fixed width, and the fields are 62 bits at most in all. The row
fits when the number is at least 0, has no bit above the layout, and every rule holds.

```assay
layout status little
    rx_ready   1
    tx_empty   1
    parity     2    <= 2
    reserved   4    = 0
    divisor    16   >= 1
    count      8

baud(word) =
    where word >= 0 and word <= 0xffffffff
    table word
        status(s) -> 115200 / s.divisor
        otherwise -> 0
```

`LAYOUT.field(number)` reads one field out of a number with no test.

## Making bits

`LAYOUT(field: value, ...)` makes a run of bits.

```assay
layout record big
    kind       8    in 1..3
    size       8 of bytes
    data       size
    mark       8    = 0xff

frame(kind, data) =
    where kind >= 1 and kind <= 3
    where len(data) <= 255 bytes
    record(kind: kind, data: data)
```

- A field whose rule is `= N` is filled in, so `mark` is not given.
- A number field that the size of a later field reads is solved from the bits given for that
  field, so `size` is not given. A field of bits that is not given is empty.
- Every other number field is given. Assay refuses a call that leaves one out.
- Each value must be known to fit its field, to be a whole count of its unit, and to pass its
  rule. Each run of bits must be known to have the size the layout gives its field. Assay
  proves these before the run or refuses the program with the duty it could not prove.

A name bound to made bits is a row of the layout, so its fields are read with no test:

```assay
twice(kind, data) =
    where kind >= 1 and kind <= 3
    where len(data) <= 255 bytes
    r = record(kind: kind, data: data)
    r.size + len(r.data)
```

Bits made inside a loop last until the end of the line that makes them. A name does not keep
them for a later pass.

## Setting fields

`LAYOUT(base, field: value, ...)` gives the base with those fields set and every other bit
kept. The base decides what comes back.

- A number gives a number. The layout must fit one number.
- The name of a row, or a name bound to made bits, gives bits. Only number fields are set,
  and a field that a size reads keeps its value.

```assay
layout control little
    enable   1
    parity   2
    stop     1
    reserved 4
    divisor  16
    spare    8

set_divisor(word, d) =
    where word >= 0 and word <= 0xffffffff
    where d >= 1 and d <= 0xffff
    control(word, reserved: 0, divisor: d)
```

When every field is given as the same operator (`+`, `-`, `&`, `|` or `^`) on that field of
the same two numbers, and each result is known to fit its field, the build uses one operation
on the whole numbers.

Two runs of bits compare with `=` and `/=`. Both lengths must be whole bytes.

## check

`check TEST` states a fact. Assay proves it before the run when it can. A check it cannot
prove is tested each time the line runs, in the interpreter and in the build, and a check
that never holds is an error before the run:

```text
check_fails.as:4:1: error: this check never holds
   │
 4 │ check double(4) = 9
   │ ^^^^^^^^^^^^^^^^^^^
   │
    the left side is 8 and the right side is 9
```

After a check, the lines below it know that it holds.

## From a Mettle program

`assay emit --lib FILE` writes a Mettle module. For each layout `NAME` it holds:

- `NAME_fits(src: uint8[]) -> bool`, the test that bytes fit the layout.
- A type for bytes that passed the test, with the name in capitals as Mettle writes types:
  `type H2Head = uint8[] where h2_head_fits(value);`.
- `NAME_FIELD(src: TYPE*)` for each field and each span, which reads that field. A number
  comes back in a declared type that holds its range. A run of bits comes back as `uint8[]`.
- `NAME_make(FIELDS..., out: uint8[]) -> int64`, which writes the bits into `out` and answers
  the count of bytes, or -1 when a size does not fit. It takes the fields that making bits
  takes, each number in the declared type of its range.

The [guide](guide.md) walks through one layout and a program that uses it.

Each definition with `where` lines is also an exported function. A run of bits is an
`AssayBits`, made with `assay_bits(pointer, length in bits)`. A definition that gives back
bits it made takes one more parameter, a `uint8*` to at least as many bytes as the longest
run the facts allow. An exported function stops the program when a `where` line does not hold
or when a length is below 0 or a part of a byte.

## Commands

- `assay FILE` checks the file, then runs it.
- `assay walk FILE [NAME]` prints the listing.
- `assay steps FILE` prints the steps.
- `assay check FILE` checks the file.
- `assay emit FILE [--lib]` prints the Mettle, with or without `main`.
- `assay build FILE [-o OUT]` builds a program through Mettle.
- `assay prove FILE` writes the facts as `prove` and `invariant` lines and has Mettle's
  prover check them. `assay build --prove` does that before it builds.
- `--fuel N` stops a run after N steps.
- `--target x86_64` or `--target riscv64` picks the register sizes of the Mettle.
