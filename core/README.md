# Assay

Assay describes bits that come from outside a Mettle program: a packet header, a device
register. You write the fields and rules as the RFC or the datasheet gives them. Assay writes
a Mettle module from that, and Mettle's prover checks the module and the code that uses it.

## Build

```bash
cd core
```

```bash
mbuild build -r
```

The binary is `build/linux/release/assay`. `mbuild test` and `mbuild test -r` run the tests.

## Example

`examples/h2/h2.as` is the header of an HTTP/2 frame:

```assay
layout h2_head big
    length     24
    kind       8
    flags      8
    reserved   1
    stream     31
    payload    length bytes
```

```bash
assay emit --lib examples/h2/h2.as > h2.mettle
```

`examples/h2/use.mettle` reads a frame through the module:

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

`H2Head` is the type of bytes that passed `h2_head_fits`. Mettle refuses a program that reads
a field of bytes it has not tested.

## Commands

- `assay emit --lib FILE` prints the Mettle module for the layouts of a file.
- `assay walk FILE [NAME]` lists each step with what is known of its value and its Mettle line.
- `assay FILE` checks a file and runs the lines outside its layouts and definitions.
- `assay check FILE` checks without running.
- `assay steps FILE` prints the steps of each definition.
- `assay build FILE -o OUT` builds a file that runs alone to a program through Mettle.
- `assay prove FILE` has Mettle's prover check every fact Assay used.

## Documents

- [Guide](docs/guide.md): a layout, the Mettle it becomes, and how a program uses it.
- [Reference](docs/reference.md): every form of the language.
- [Design](docs/design.md): how it works and how each part is checked.
- [Prior work](docs/prior-work.md): the search behind each claim, with sources.
- [Prior work for the Mettle module](docs/prior-work-boundary.md): the search of 2026-12-16
  for layouts that come out as typed host code.

## License

The [README at the root](../README.md#license) states the license.
