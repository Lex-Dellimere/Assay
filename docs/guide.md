# Guide

## How a host and a script meet

```mermaid
flowchart LR
  G["@give fn"] -->|assay_give| M[Assay machine]
  S["@shape struct"] -->|assay_shape| M
  O["@open fn"] -->|assay_open| M
  T[script text] -->|assay_load| M
  M -->|binds| O
  O -->|no script: its own body| H[host code]
  O -->|script: assay_run| M
```

Mettle generators write all glue at compile time. `@give` writes a function that reads argument
words and calls the host function. `@shape` writes a table of field names, types and offsets.
`@open` keeps the function's body and adds a test of one global before it. When no script
replaces the function, the test fails and the body runs. When a script defines a function of the
same name and types, `assay_load` sets the global, and calls go to the script.

## The language

A script is Mettle source. It holds `fn`, `var` and `const` at its top, and inside functions the
statements `var`, `const`, `if`, `while`, `for i in a..b`, `return`, `break`, `continue`,
assignment and calls. It has no floats, arrays, struct values, allocation, methods, imports or
string interpolation. It reaches the world only through functions the host gives and structs the
host shapes.

Every script in `tests/programs` also builds as Mettle with the runner's host functions, and
prints the same. The test `same_as_mettle` checks this.

The checker follows Mettle's integer rules.

- An integer literal with no other type near it is `int32`.
- Arithmetic on types narrower than 32 bits runs as `int32`. A result stores back into its own
  narrow type, so `u = u + 10` works on a `uint8`.
- A narrower value widens into a wider type on its own. An unsigned value widens into a wider
  signed type. A signed value never widens into an unsigned one.
- Mixing signed and unsigned of one width needs a cast.
- A `char` passes where `uint8` is expected, because Mettle reports `char` parameters and fields
  of host code as `uint8`.
- `{` in a string is written `{{`.

Mettle refuses a division unless it can prove the divisor is not zero. A script may divide by any
value, and a zero divisor fails that call.

Values live in 8-byte words on every target. A `string` or `uint8[]` takes two words, a pointer
and a length, and copies the way Mettle copies them.

## Loading and updates

`assay_load` compiles the whole script before it touches the machine. A script that does not
compile, or whose global initializers fail, leaves the old script bound and running. A script that
loads replaces every binding at once and starts its globals from their initializers.

A string a script stores in a host struct points into the script's own text, and stays valid until
`assay_free`, across later loads. A host that keeps such a string past `assay_free` copies it with
`str_dup`.

`examples/live` reloads its script from disk whenever the file changes, while it runs, on x86-64
and on riscv32 under qemu.

## Failures

A call that fails keeps whatever it stored before the failure, then the host's own function runs
and `assay_failures` goes up by one. Fuel bounds the loop passes and script calls of one call from
the host, so a script that loops forever costs at most its fuel.

## Checked values

A script stores plain integers. A host that needs a declared type checks the value first, and
Mettle refuses to build a host that skips the check. `examples/config` reads a port from a script
into `type Port = int32 where value >= 1 && value <= 65535`; without its range test the build
stops with "cannot prove `value >= 1` for `p`, which 'Port' requires".

## Cost

`examples/filter/run.sh count` counts instructions for a million packets with valgrind.

```mermaid
xychart-beta
  title "Instructions for one million packets, x86-64"
  x-axis ["filter built in", "no script", "filter as script"]
  y-axis "millions" 0 --> 700
  bar [84, 69, 640]
```

An `@open` function with no script costs about 11 instructions per call against the same
function with no `@open`, 68.8 million against 57.4 million for a million calls. The filter as a
script takes about 7.6 times the instructions of the same file built in as Mettle. A host that
wants the speed back appends the script to its own source, as `examples/filter/run.sh` does with
`native.mettle`.

## Targets

`tests/targets.sh` builds the test runner for `riscv64-linux` and `riscv32-linux` and runs every
test under qemu, against the same golden output as x86-64.
