# Lepton

Lepton is a small scripting language that checks a program before it starts. A function says
what it takes, and the loader calls it with small values and refuses to start a program in
which such a call fails.

## Build

```bash
mbuild build -r
build/linux/release/lepton examples/words.neu
```

`mbuild test` runs the tests in the debug and release profiles. `mbuild bench` runs the
benchmarks. The interpreter is written in [Mettle](https://github.com/The-Mettle-Project/Mettle).

## Example

`largest` takes an array of numbers and gives the largest one.

```text
def numbers = fun (xs: array) -> xs.all(fun (x) -> type(x) == "number");

def largest = fun (xs: numbers): num -> xs.sort()[#xs - 1];

printf("?\n", largest([3, 9, 4]));
```

The program does not start. The loader tried `largest` on small arrays of numbers first:

```text
largest.neu:3:5: error: largest([]) fails
    def largest = fun (xs: numbers): num -> xs.sort()[#xs - 1];
        ^
largest.neu:3:50: error: index -1 is out of range (it is empty)
    def largest = fun (xs: numbers): num -> xs.sort()[#xs - 1];
                                                     ^
  in largest (largest.neu:3)
```

A guard that keeps the empty array out makes the claim true, and the program prints 9.

```lepton
def numbers = fun (xs: array) -> #xs > 0 && xs.all(fun (x) -> type(x) == "number");

def largest = fun (xs: numbers): num -> xs.sort()[#xs - 1];

check largest([2, 7, 1]) == 7;

printf("?\n", largest([3, 9, 4]));
```

## Benchmarks

Ten programs ran in six languages on one machine. The times are the best of five runs, in
milliseconds.

- Printing one line and exiting takes Lepton 0.34, Lua 0.52, Perl 0.96, Python 8.6, Node 17
  and Ruby 39.
- Making 1.5 million small objects takes Node 20, Lepton 91, Lua 177, Python 191, Ruby 221
  and Perl 561.
- Sorting 300000 numbers takes Lepton 65, Perl 70, Lua 86, Ruby 86, Python 97 and Node 120.
- Seven million calls take Node 35, Lua 88, Lepton 107, Python 169, Ruby 197 and Perl 604.
- Counting words in a map takes Node 31, Perl 40, Lua 46, Lepton 47, Python 54 and Ruby 156.

Lepton is faster than Ruby in all ten programs, than Perl and Python in nine each, than Lua in
seven and than Node in three. [docs/benchmarks.md](docs/benchmarks.md) has every program and
its times.

## Documentation

- [Language reference](docs/reference.md)
- [Library](docs/lib/README.md)
- [Benchmarks](docs/benchmarks.md)
- [Architecture](docs/architecture.md)
- [Examples](examples)

## License

Lepton is a rewrite of [Lepton-Lang](https://github.com/DrkWithT/Lepton-Lang) by DrkWithT. That
repository has no license file, and this one has none.
