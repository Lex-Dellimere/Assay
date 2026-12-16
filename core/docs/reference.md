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

## A layout in one number

A layout whose fields are numbers with no unit and no rule, 62 bits at most in all, also
describes one number. `LAYOUT.field(number)` reads a field out of a number, and
`LAYOUT(field: value, ...)` makes the number from its fields. Each value must be known to fit
its field.

```assay
layout counts big
    a 8
    b 8
    c 8
    d 8

add4(x, y) =
    where x >= 0 and x <= 0xffffffff and x & 0x80808080 = 0
    where y >= 0 and y <= 0xffffffff and y & 0x80808080 = 0
    counts(
        a: counts.a(x) + counts.a(y),
        b: counts.b(x) + counts.b(y),
        c: counts.c(x) + counts.c(y),
        d: counts.d(x) + counts.d(y))
```

When every field is the same operator (`+`, `&`, `|` or `^`) on that field of the same two
numbers, the build uses one operation on the whole numbers. The `where` lines above keep each
count at most 127, so no sum passes 8 bits, and `add4` is built as `x + y`.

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

`assay emit --lib FILE` writes the definitions as a Mettle module with no `main`. Each
definition with `where` lines is an exported function. A run of bits is an `AssayBits`, made
with `assay_bits(pointer, length in bits)`.

```mettle
import "std/io";
import "ipv4";

fn main() -> int32 {
  var packet: uint8[20] = [
    0x45, 0x00, 0x00, 0x14, 0x00, 0x00, 0x40, 0x00, 0x40, 0x11,
    0xb8, 0xc0, 0xc0, 0xa8, 0x00, 0x01, 0xc0, 0xa8, 0x00, 0xc7
  ];
  println("hops left: {hops(assay_bits(&packet[0], 160))}");
  return 0;
}
```

`examples/embed/run.sh` writes the module from `ipv4.as`, builds this program and runs it:

```text
hops left: 64
```

An exported function stops the program when a `where` line does not hold or when a length
is below 0 or a part of a byte.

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
