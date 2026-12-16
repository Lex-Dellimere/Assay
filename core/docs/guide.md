# Assay guide

Assay describes bits that come from outside a Mettle program, such as a packet header or a
device register. You write the fields and their rules as the RFC or the datasheet gives them.
Assay writes a Mettle module from that, and Mettle's own prover checks the module and the code
that uses it.

Assay computes nothing that Mettle computes. The logic of a program stays in Mettle.

## A layout

`examples/h2/h2.as` holds the header of an HTTP/2 frame, as RFC 9113 section 4.1 draws it:

```assay
layout h2_head big
    length     24
    kind       8
    flags      8
    reserved   1
    stream     31
    payload    length bytes
```

Each line is one field: its name, then its width in bits. `big` numbers the bits from the
highest bit of the first byte, as RFCs do. `little` numbers them from the lowest bit of the
first byte, as datasheets do. The width of `payload` is a size that reads an earlier field.

## The Mettle that comes out

```bash
assay emit --lib examples/h2/h2.as > h2.mettle
```

The module holds these declarations for the layout:

```mettle
export type H2HeadLength = uint32 where value <= 16777215;
export type H2HeadReserved = uint8 where value <= 1;
export type H2HeadStream = uint32 where value <= 2147483647;

export fn h2_head_fits(src: uint8[]) -> bool
export type H2Head = uint8[] where h2_head_fits(value);

export fn h2_head_length(src: H2Head*) -> H2HeadLength
export fn h2_head_kind(src: H2Head*) -> uint8
export fn h2_head_flags(src: H2Head*) -> uint8
export fn h2_head_reserved(src: H2Head*) -> H2HeadReserved
export fn h2_head_stream(src: H2Head*) -> H2HeadStream
export fn h2_head_payload(src: H2Head*) -> uint8[]

export fn h2_head_make(
  kind: uint8,
  flags: uint8,
  reserved: H2HeadReserved,
  stream: H2HeadStream,
  payload: uint8[],
  out: uint8[]
) -> int64
```

- `h2_head_fits` holds every test of the layout: the bytes are long enough for each field,
  and each rule holds.
- `H2Head` is the type of bytes that passed that test. Mettle gives a slice this type only
  after the test.
- One function reads each field. It takes the address of an `H2Head` and reads only the
  bytes that field needs. A number comes back in a declared type that holds its range. Where
  a rule of the layout gives a bound that the bits alone do not, the reader keeps one
  comparison for that bound, so that Mettle can prove the type.
- `h2_head_make` writes the bytes of a frame into `out` and answers the count of bytes, or -1
  when the values do not fit.

## Using it from Mettle

`examples/h2/use.mettle`:

```mettle
// reads one http 2 frame through the module written from h2.as
import "std/io";
import "h2";

fn main() -> int32 {
  var bytes: uint8[12] = [0, 0, 3, 1, 4, 0, 0, 0, 5, 0xaa, 0xbb, 0xcc];
  var src: uint8[] = { data: &bytes[0], length: 12 };
  if (!h2_head_fits(src)) {
    return 1;
  }
  var head: H2Head = src;
  println("stream {h2_head_stream(&head)}, {h2_head_length(&head)} bytes");
  return 0;
}
```

```text
stream 5, 3 bytes
```

Take the test away and Mettle refuses the program:

```text
error[P0001]: cannot prove `h2_head_fits(value)` for `src`, which 'H2Head' requires
```

A field's declared type carries its range into the rest of the program. `examples/wire`
indexes an array of four entries by the `kind` of a record, a field with the rule
`in 1..3`, and `mettle --explain` reports:

```text
1 bounds check not emitted: the index's declared type already proves it in range
line 38 in main: 'RecordKind' holds 1..3, inside an array of 4  [P0002]
```

## What the maker fills in

`h2_head_make` takes no `length`. The layout says `payload length bytes`, so Assay solves the
length from the payload given. A field whose rule is `= N` is filled in the same way. Each
other duty is one of two kinds:

- A duty on a number is the declared type of that parameter, and Mettle proves it where the
  maker is called.
- A duty on the size of bytes is tested when the maker runs. The maker answers -1 when the
  payload is longer than the 24 bit length can say, or when `out` is too short.

## Rules, units and sizes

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

- A rule follows the width: `= 4`, `>= 20 bytes`, `in 1..3`. It reads its own field and the
  number fields before it.
- `of UNIT` says the field counts units of that many bits. `ihl` above is a size in bits, so
  `ihl >= 20 bytes` compares like with like.
- A width may be a size over earlier fields. `len(this)` in a size is the length of all the
  bits read.
- `NAME = FIRST..LAST` names the bytes from one field through another.
- `where TEST` on a line of its own states a rule over several fields.

Two rules on fields that share a byte become one test. `version = 4` and `ihl >= 20 bytes`
are built as one range test on the first byte.

## Seeing each step

`assay walk FILE` lists every step the tool made from a description: the micro operation on
bits, what is known of its value, and the Mettle line it became. The steps are `take` (read a
field), `in` and the comparisons (test it), `need` (leave when a test fails), `put` (write a
field) and `fill` (copy bytes in).

## Measured against std/http2

`examples/h2/host.mettle` runs the module beside `h2_frame_header_read` and
`h2_frame_header_write` of Mettle's `std/http2` on 100,000 frames of random bytes, of which
48,527 fit. Both agree on every frame, and the maker gives back the bytes of every frame that
fits. `mbuild test` runs this.

`examples/h2/bench.sh` counts instructions under valgrind for 10,240,000 reads. Mettle is
0.18.0 on x86-64.

- The code `std/http2` writes by hand: 588,762,581 instructions, 57 a read.
- The module written from the 7 line layout in `h2.as`: 869,961,897 instructions, 85 a read.

The written module is slower here. Counted by source line, the field code costs the same or
less (9 instructions for `stream` against 15 by hand). The extra cost is the slice that is
built for the test and read again by each field reader, and the length that is read twice.

## What the old surface is for

A file can still hold definitions, tables, loops and `print`, and `assay FILE` runs it. The
test suite uses that to run a description on bits in the interpreter and to compare it with
the build. Write the logic of a program in Mettle.

## Not built

- A field that is itself a layout, and a field whose value picks the layout that follows.
- A register at an address with a rule for each field on how it may be read and written.
- The order of accesses or messages, and a bound on steps, beside a layout.
- A rule that calls a Mettle function, such as a checksum.
