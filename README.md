# Assay

Assay is a minimal language that can use the interpreter or be translated to [mettle](https://github.com/The-Mettle-Project/Mettle) then compiled, that checks a program before it starts. A function says
what it takes, and the loader calls it with small values and refuses to start a program in
which such a call fails.

One note for assay is that all numbers are float64 for now. Going forward after an update to assay, numbers no matter the type will be the largest supported by the architecture you are either compiling for, or running the interpreter on. If you wish to have a different type, you will be able to design your own layout and types, extending on the type description functionality. There will be an optimization pass to "stuff" values together and ensure proper layouts are made to be consistent with different operating systems and archetectures.

# Goals
The goal of this language is personal and provides an adition to [mettle](https://github.com/The-Mettle-Project/Mettle) i find myself needing. With Assay i can write 
very specific components in a higher level of abstraction with minimal overhead. Assay allows for a programmable garbage
collector and provides the same luxuries as [mettle](https://github.com/The-Mettle-Project/Mettle) such as meta programming, 
a programmable AST, reflection and so on. The language there for does not depend on libc or any other component other than mettle, and mettle has no dependencies. What I write with assay are system scripts, rule sets (firewalls, config...), program verifications, and general netcode. Once the basic implementation is complete I will be orienting this language towards the general embedded space as an addition to mettle and using it as a protocol to be executed by mettle. This means the how i use Assay will be with it embedded within mettle code much like Lua to C.

# Coming Soon
A few things are left implement. Types `[T]`, choices without numbers (`type state = locked | unlocked`), `when` over subjects with every case required, `where` and `gives` on functions, required types, and a more intelligent check pass. `Namespaces`, `lazy`, `static`, and the collector module, macros, and replacing `objects` with `records`. Then a fixed tier that allocates nothing, with types defined from bits, regions and `once` for cleanup, description and implementation files, pointers into simulated memory, and `assay build`

## Build

```bash
mbuild build -r
build/linux/release/assay examples/words.as
```

Building needs the [Mettle](https://github.com/The-Mettle-Project/Mettle) compiler and its
`mbuild` tool on the path. The interpreter is written in Mettle and its standard library. The
binary that comes out is static and needs neither to run.

`mbuild test` runs the tests in the debug and release profiles. `mbuild bench` runs the
benchmarks.

## Example

`largest` takes an array of numbers and gives the largest one.

```text
type numbers = array where it.all(fn (x) { type(x) == "number" })

fn largest(xs: numbers) -> num { xs.sort()[len(xs) - 1] }

print(largest([3, 9, 4]))
```

The program does not start. The loader tried `largest` on small arrays of numbers first:

```text
largest.as:3:4: error: largest([]) fails
    fn largest(xs: numbers) -> num { xs.sort()[len(xs) - 1] }
       ^
largest.as:3:43: error: index -1 is out of range (it is empty)
    fn largest(xs: numbers) -> num { xs.sort()[len(xs) - 1] }
                                              ^
  in largest (largest.as:3)
```

A guard that keeps the empty array out makes the claim true, and the program prints 9.

```assay
type numbers = array where len(it) > 0 and it.all(fn (x) { type(x) == "number" })

fn largest(xs: numbers) -> num { xs.sort()[len(xs) - 1] }

check largest([2, 7, 1]) == 7

print(largest([3, 9, 4]))
```

## Describing data

A packet is described once. Its size, its encoding, its decoding and the checks on hostile
bytes all follow from that description.

```assay
type msg_kind = u8 where it < 4

type header = { version: u4, flags: u4, kind: msg_kind, seq: u16 } big

let wire = header.encode(header { version: 1, flags: 0, kind: 2, seq: 300 })
print(header.size, header.decode(wire).seq)
```

Before the program runs the loader proves that decoding an encoded header gives it back, and
that empty, short, long and corrupt bytes give a failure and never a fault.
[examples/packet.as](examples/packet.as) builds a game packet from a header, and
[examples/frame.as](examples/frame.as) reads frames whose body length comes from the header and
whose crc is checked by a `where` on the frame.

## Benchmarks

Ten programs ran in six languages on one machine. The times are the best of five runs, in
milliseconds.

- Printing one line and exiting takes Assay 0.3, Lua 0.53, Perl 1, Python 8.87, Node 18 and
  Ruby 40.
- Seven million calls take Assay 14, Node 39, Lua 91, Python 183, Ruby 204 and Perl 639.
- Ten million passes of a loop take Assay 11, Node 30, Lua 52, Ruby 179, Python 288 and
  Perl 370.
- Sorting 300000 numbers takes Assay 72, Perl 83, Lua 94, Ruby 95, Python 110 and Node 144.
- Making 1.5 million small objects takes Node 23, Assay 98, Lua 189, Python 202, Ruby 252
  and Perl 599.
- Counting words in a map takes Node 34, Perl 44, Assay 52, Lua 53, Python 64 and Ruby 176.

Assay is faster than Lua and Ruby in all ten programs, than Perl and Python in nine each and
than Node in six. [docs/benchmarks.md](docs/benchmarks.md) has every program and its times.

## Documentation

- [Guide](docs/guide.md)
- [Language reference](docs/reference.md)
- [Library](docs/lib/README.md)
- [Benchmarks](docs/benchmarks.md)
- [Architecture](docs/architecture.md)
- [Examples](examples)

## License

Assay is a rewrite of [Lepton-Lang](https://github.com/DrkWithT/Lepton-Lang) by DrkWithT. That
repository has no license file, and this one has none.
