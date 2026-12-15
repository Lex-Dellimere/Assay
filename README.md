# Assay

Assay is a small scripting language that checks a program before it starts. A function says
what it takes, and the loader calls it with small values and refuses to start a program in
which such a call fails.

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
def numbers = fun (xs: array) -> xs.all(fun (x) -> type(x) == "number");

def largest = fun (xs: numbers): num -> xs.sort()[#xs - 1];

printf("?\n", largest([3, 9, 4]));
```

The program does not start. The loader tried `largest` on small arrays of numbers first:

```text
largest.as:3:5: error: largest([]) fails
    def largest = fun (xs: numbers): num -> xs.sort()[#xs - 1];
        ^
largest.as:3:50: error: index -1 is out of range (it is empty)
    def largest = fun (xs: numbers): num -> xs.sort()[#xs - 1];
                                                     ^
  in largest (largest.as:3)
```

A guard that keeps the empty array out makes the claim true, and the program prints 9.

```assay
def numbers = fun (xs: array) -> #xs > 0 && xs.all(fun (x) -> type(x) == "number");

def largest = fun (xs: numbers): num -> xs.sort()[#xs - 1];

check largest([2, 7, 1]) == 7;

printf("?\n", largest([3, 9, 4]));
```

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

- [Language reference](docs/reference.md)
- [Library](docs/lib/README.md)
- [Benchmarks](docs/benchmarks.md)
- [Architecture](docs/architecture.md)
- [Examples](examples)

## License

Assay is a rewrite of [Lepton-Lang](https://github.com/DrkWithT/Lepton-Lang) by DrkWithT. That
repository has no license file, and this one has none.
