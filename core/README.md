# Assay

Assay is a language for code that reads and checks bits where they enter a system, such as
packet headers and device registers. It has no declared types. You write the layout and its
rules as the RFC or the datasheet gives them, and Assay works out the range of every value,
picks its width, and writes Mettle.

## Build

```bash
cd core
```

```bash
mbuild build -r
```

The binary is `build/linux/release/assay`. `mbuild test` and `mbuild test -r` run the tests.

## Example

`docs/examples/step.as` is one step of a CRC:

```assay
# one step of a crc with the polynomial 0x07
step(c) =
    where c >= 0 and c <= 255
    table c & 0x80
        0         -> (c << 1) wrap 8
        otherwise -> ((c << 1) ^ 0x07) wrap 8

print step(0x31), step(0x80)
```

```bash
assay docs/examples/step.as
```

```text
98 7
```

`assay walk docs/examples/step.as step` lists each source line, the steps it became, what is
known of each value, the values of the run, and the Mettle written for it:

```text
   4 │     table c & 0x80
     │   t4 = and c 128                0..128 step 128, 8 bits     var t4: uint32 = c & (uint32)128;
     │     <- 0, 128 (2 times)
     │   rows
   5 │         0         -> (c << 1) wrap 8
     │     row
     │       t5 = eq t4 0              yes or no
     │         <- yes, no (2 times)
     │       need t5                                               if (t4 == (uint32)0) {
     │       t6 = shl c 1              0..254 step 2, 8 bits       var t6: uint32 = c << (uint32)1;
     │         <- 98
     │       t3 = wrap t6 8            0..254 step 2, 8 bits       t3 = t6;
     │         the value is in range already, so this is a plain copy
     │         <- 98
```

In the first row `c & 0x80` is 0, so `c` is at most 127 and `c << 1` is at most 254. Assay
knows that, and the `wrap 8` of that row costs nothing in the build.

## Commands

- `assay FILE` checks the file and runs it.
- `assay walk FILE [NAME]` prints the listing, for every definition or for one.
- `assay steps FILE` prints the steps of each definition.
- `assay check FILE` checks without running.
- `assay emit FILE` prints the Mettle. With `--lib` it leaves out `main`, so a Mettle program
  can import the result.
- `assay build FILE -o OUT` writes `OUT.mettle` and builds `OUT` with `mettle --build --release`.
- `assay prove FILE` has Mettle's prover check every fact Assay used.

## Documents

- [Reference](docs/reference.md): every form of the language.
- [Design](docs/design.md): how it works and how each part is checked.
- [Prior work](docs/prior-work.md): the search behind each claim, with sources.

## License

The [README at the root](../README.md#license) states the license.
