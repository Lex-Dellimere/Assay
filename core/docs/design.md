# Assay design

## What Assay is for

Mettle proves things about code. A byte that arrives from a wire or a register is any `uint8`
to it until code tests it. Assay states what such bytes are: the fields, their widths and
units, and the rules an RFC or a datasheet gives. It computes nothing that Mettle computes.

From a layout Assay writes a Mettle module: the test that bytes fit, a declared type for
bytes that passed it, a reader for each field, and a maker. Mettle's prover checks the module
and refuses a program that reads a field of bytes it has not tested.

A layout is a relation between a run of bits and its fields. Reading asks for the fields
given the bits, making asks for the bits given the fields, and a length field that is not
given is solved from the sizes of the data. Assay settles which side is known when it writes
the Mettle, so each use is straight code with no search when it runs.

A file can also hold definitions, tables, loops and `print`, and can run alone. The tests use
that to run a description in the interpreter and to compare it with the build.

## What Mettle does alone

`examples/in_mettle/wire.mettle` is one Mettle file with no Assay in it. A generator of 40
lines, written in Mettle with `@generate`, reads a struct whose field types state their
widths and takes a rule as an argument of its decorator. It writes the fit test, the declared
type for bytes that passed it and a reader for each field. The program prints what the module
Assay writes for the same header prints, and its fit test refuses a byte that breaks the
rule. `mbuild test` runs it.

So the part of Assay that a Mettle program uses can be a Mettle package of generators. Mettle's
own aims refuse a second language where Mettle can do the work (section 4 of its ideology
page). Assay as a language with its own compiler has no use that Mettle lacks.

What this folder still gives such a package:

- The shape Mettle accepts and enforces: `type T = uint8[] where fits(value)`, readers that
  take the address of the typed slice, bytes joined with `*` and `+`.
- The way to solve a length field from the sizes given, and to fold two rules on one byte
  into one range test.
- The comparison with `std/http2`, with its instruction counts.
- The two prior work searches.

The module Assay writes is also unfinished. A fuzzer that was stopped before it was reviewed
(`notes/fuzz_wire.py`, outside git) kept 11 layouts whose module Mettle refuses to build.
Mettle could not prove the declared type of a field wider than 32 bits, and of some fields
with a lower bound from a rule. None of the 11 is fixed.

## One description for the wire and for every value

A description is a set of whole numbers: a range, and the bits that are known. A layout field
is one. `ihl 4 of 4 bytes >= 20 bytes` describes the numbers 160 to 480 in steps of 32.

Assay keeps the same kind of description for every value in the program. It computes them
where you did not write them. The listing prints them in the words a layout uses:

```text
     │       t9 = and t6 15            5..15, 4 bits               var t9: uint32 = t6 & (uint32)15;
     │       p.ihl = mul t9 32         160..480 step 32, 9 bits
     │           var p_ihl: uint32 = t9 * (uint32)32;
```

A check is the question whether one description lies inside another. A width is the count of
bits that holds a description. So the description does the work of a type, and nobody writes
it except at the boundary.

## The path of a program

```mermaid
flowchart LR
  S[source] --> P[syntax tree]
  P --> B[steps]
  B --> F[run on descriptions]
  B --> R[run on bits]
  B --> M[Mettle, one line a step]
  F -->|a fact for each step| R
  F -->|widths and removed work| M
  F --> W[listing]
  R -->|values of the run| W
  M -->|code of each step| W
  M --> N[native binary]
```

The steps are a small bytecode. Each step is one line such as `t6 = shl c 1`. Blocks open and
close in the list itself (`if`, `rows`, `row`, `for`, `each`, `repeat`, `end`, `next`), as in
WebAssembly, so the list reads top to bottom and never jumps backward except at `next`.

The same steps are used three times.

- The facts pass runs them on descriptions. It gives each step the description of its value,
  each test a verdict (always, never, either), each loop a count of passes, and each
  definition the most steps it can take.
- The interpreter runs them on bits.
- The emitter writes one Mettle statement for each step.

`assay walk` prints all three for each step, under the source line the step came from.

The steps read and write bits with five operations. `take` reads a field, `slice` views a
run, `room` makes a run of a size the facts bound, `put` writes a number into it and `fill`
copies a run into it. A layout holds no step of its own: lowering breaks a read or a make of
a layout into these, with `need` for a test that can fail and `must` for a duty the facts
have to prove.

## How facts are found

- A step on numbers has a rule for ranges and a rule for known bits. The rules for known bits
  are those of the Linux eBPF verifier (Vishwanathan and others 2022). After each step the
  range and the bits tighten each other.
- A test narrows what it read. Inside the row `0 -> ...` of `table c & 0x80`, `c` has bit 7
  clear, so it is 0 to 127. The narrowing goes back through `and`, `mod`, `len`, a copy and a
  constant offset.
- A test between two values is kept as an order. After `length >= ihl` the difference
  `length - ihl` is at least 0.
- A table row that fails passes its narrowed state to the next row. A table with no
  `otherwise` is complete when nothing reaches its end.
- A loop is solved in one of three ways. Values that stop changing after a few passes are
  done. A name that only gains or loses a bounded amount on each pass gets that amount times
  the count of passes. A short loop is run pass by pass. Any other loop is an error that asks
  for `wrap` or `clamp`.
- A definition is analysed once for each different set of argument descriptions. A
  definition with `where` lines is also analysed alone, for every value the lines allow, and
  that analysis is the one the build uses.

## What the facts change in the build

Each item below shows in the listing at the step it touches.

- Two rules on fields that share a byte become one range test. `version = 4` and
  `ihl >= 20 bytes` become `(t6 - 69) <= 10` on the first byte. gcc 14.2 and clang 20.1 keep
  two tests for the same C (see [prior work](prior-work.md), idea 6).
- A test that always holds is not built. In the IPv4 layout the width of `options` is
  `ihl - 20 bytes`, which the rule on `ihl` makes at least 0, and the width of `payload` is
  `length - ihl`, which the rule `length >= ihl` makes at least 0. Neither test is in the
  binary.
- The place of a field is kept as a constant plus earlier fields, so the end of the IPv4
  payload, `160 + (ihl - 160) + (length - ihl)`, is `length`, and the test that the packet
  is long enough is `length <= len(packet)`.
- Fields packed in one number are worked on together. When each field of the result is the
  same operator on that field of the same two numbers, and each result is known to fit its
  field, the build is one operation on the whole numbers. Four sums of 8 bit counts are built
  as `x + y`. gcc 14.2 and clang 20.1 keep four masked sums for the same C (see
  [prior work](prior-work.md), idea 5).
- A `wrap` or `clamp` of a value already in range is a copy.
- A value the facts know exactly is written as a constant.
- A step whose value nothing reads is not built.
- A call that passes the `where` lines of its target by proof skips their tests. The
  exported form of a definition keeps them, and also refuses a run of bits whose length is
  below 0 or a part of a byte.
- A local takes a 32 bit register on x86-64 when its range fits and a 64 bit register on
  riscv64. A number is mathematical, so either width gives the same result.

## How each part is checked

Every claim in this document rests on one of these checks, and each check is in the tree.

- The rules of the facts pass are tested against every case at small sizes.
  `tests/facts_test.mettle` builds descriptions from ranges inside -9..9, from every pattern of
  known bits over 4 bits, and from subsets of a few small sets, then checks every operator on
  every pair: the result must hold what the real operator gives for every member. It also runs
  1 000 000 to 5 000 000 random cases per operator near the 63 bit edges. It runs 35 checks
  and 203 632 012 cases. Its first run found two faults in the rules, which are fixed.
- The interpreter holds every value against its fact. A value outside its description stops
  the run with `assay is wrong here`. It also holds the count of steps of each call against
  the most the facts gave.
- Every test program runs in the interpreter and as a built binary, and both must print the
  same. The build must give no warning from Mettle. The same programs are built for riscv64
  and run under qemu.
- A fuzzer in `tools/fuzz.py` writes random programs, compares the interpreter with the build,
  and compares both with its own evaluator. It found twelve faults. Three gave a wrong
  answer in the built program while the interpreter was right: a table row whose second test
  never holds was written as a plain `if` and `else`, so the row after it was skipped; a shift
  by 32 or more ran in a 32 bit register; and a clamp was written at the width of its operand
  with a bound that width cannot hold. One was in the facts pass, which ran without end on a
  name copied to itself. Two let a constant leave the range of a number unnoticed. One
  refused a valid call whose `where` line takes `mod 3`. The rest broke the build of the
  written Mettle. Each is fixed, and 23 of its programs are tests under `tests/found`. A later
  run found one more in the facts: the bound of a `for` loop was read again on each pass when
  the body bound it again. Reading the emitter found two that the fuzzer had not: the build
  read the count of a `repeat` and the bits of a `for` again on each pass. Those three are
  fixed and kept as tests, and 4 500 fresh programs gave no finding after them.
- The module written for a layout is checked by Mettle itself, since every number it gives
  back has a declared type that Mettle proves, and by `examples/h2`, which runs it beside the
  frame header code of Mettle's `std/http2` on 100 000 frames of random bytes. Both agree on
  every frame, and the maker gives back the bytes of each frame that fits.
- Each idea was searched in published work before it was called new, and the search with its
  sources is in [prior work](prior-work.md).

- `assay prove FILE` has Mettle's prover check the facts again. It writes a second form of
  the program in which every number is 64 bits wide and nothing is removed on the strength
  of a fact. Each definition first tests that the values given lie where the analysis took
  them to lie. Each fact of a step is a `prove` line. Each call is preceded by `prove` lines
  for the range and the step of each value it gives, and the range of its result is proven at
  each `return` of the definition called. Each loop starts with an `invariant` line. A test
  that the fast build drops is a `prove` line here. Mettle proves 13 facts of
  `crc.as`, 12 of `sum.as`, 10 of `tables.as`, 29 of `loops.as`, 24 of `ipv4.as`, 39 of
  `layouts.as`, 75 of `lanes.as`, 9 of `register.as`, 24 of `words.as` and 66 of `make.as`
  under `tests/programs`, 301 in all, and these are tests of the suite. A loop inside a loop
  gets an invariant against the value at its entry, and a loop the facts solved pass by pass
  gets one that states each pass. A wrong fact is
  refused with the value that breaks it: with the bound of one step lowered by 1, Mettle
  answers `prove in step_3 does not hold; it fails at c = 255`. The proof covers ranges and
  the steps of lengths. A `where` line that states more than a range is checked at a call by
  Assay alone.

## Measurements

The test is `bench/run.sh`: check an IPv4 header (version, header length, total length,
checksum) and return its hop count, 10 240 000 times over 256 headers of 20 to 60 bytes, a
quarter of them spoiled. The count of instructions comes from valgrind and does not change
with the load of the machine. Mettle is 0.18.0 and gcc is 14.2.0, on x86-64.

- Assay through Mettle: 2 347 836 980 instructions, 229 a call.
- The same work written by hand in Mettle: 2 076 356 976 instructions, 203 a call.
- The same work in C with gcc -O2: 1 779 040 781 instructions, 174 a call.

The checksum loop takes 1.64 billion instructions in the Assay build and 1.63 billion in the
hand written Mettle, counted by source line. Outside the loop the Assay build does three
things the hand written code does not: it tests that the length given is a whole count of
bytes, it tests the `where` line, and it keeps sizes in bits and turns them back to bytes.

## Measured against std/http2

`examples/h2/bench.sh` reads 10 240 000 frame headers, a quarter of them cut short.

- `h2_frame_header_read` of `std/http2` with the two length tests its caller writes:
  588 762 581 instructions, 57 a read.
- The module written from the 7 line layout: 869 961 897 instructions, 85 a read.

Both give the same result. Counted by source line, the code of each field costs the same or
less in the written module (9 instructions for the stream field against 15). The extra cost
is the slice that is built for the test and read again by each reader, and the length field,
which the test and its reader both read.

## Borrowed and new

- Ranges with known bits come from the eBPF verifier, and the inclusion check for ranges
  from Wuffs. No system found uses one notation for the wire layout and for the inferred
  fact of every value.
- Stepping through inferred facts comes from abstract debuggers (Holter and others 2024,
  Mopsa). Running one definition on values and on descriptions comes from Darais and others
  2017. No tool found lists the value, the fact and the written code of each step together.
- Fusing equal tests on adjacent fields comes from DPF (Engler and Kaashoek 1996), and gcc and
  LLVM do it for bit fields. A fixed field beside a range field as one range test was found
  in no work read and in neither compiler tested.
- Arithmetic on several fields inside one register is Lamport 1975, done by hand, and SWARC
  (Fisher and Dietz 1998) has it as a language feature with masks. Dropping the masks because
  the ranges prove that no carry crosses a field was found in no work read and in neither
  compiler tested.
- Writing inferred facts for the prover of the target is the certifying compiler of Necula
  and Lee 1998.
- An error that names the condition that separates failing inputs is Extrapolate (Braquehais
  and Runciman 2017).

[Prior work](prior-work.md) has each source with its link and what was read of it.

A second search on 2026-12-16 covered the Mettle module. It is in
[prior work for the Mettle module](prior-work-boundary.md).

- A parser whose results carry the host's own refinement types exists: EverParse for F*, a
  packet language inside Idris, and RecordFlux for SPARK.
- One description read both ways exists: Nail, Narcissus, construct, DFDL and Scapy. In each
  the length on output equals a count, or the author writes the expression for it. The search
  found no tool that solves the length field from the size rule of the parse side alone.
- Register descriptions that give typed accessors exist: svd2rust and tock-registers.
- The search found no work that states that the host compiler removes later checks in user
  code on the strength of the types a parser gives back. `mettle --explain` reports that for
  the module Assay writes.
- The search found no single system that covers wire layouts, makers and registers from one
  description for one host. RecordFlux is the nearest.

## Not built

- A field that is itself a layout, and a field whose value picks the layout that follows.
- A register at an address with a rule for each field on how it may be read and written.
- The order of accesses or messages, and a bound on steps, beside a layout.
- A rule that calls a Mettle function, such as a checksum.
- Content facts for bits a call gives back. A row has to test bits a call made, though a
  name bound to made bits in the same definition is read with no test.
- Numbers of 64 bits without a sign.
