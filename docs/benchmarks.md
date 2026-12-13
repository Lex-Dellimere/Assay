# Benchmarks

Ten programs, each written the same way in every language. The source is in
[`bench/`](../bench). Each program runs five times and the best wall time counts.
The start program runs fifty times. Lepton runs its check pass in every run.

All times are in milliseconds.

Node compiles the code it runs most to machine code. The other five interpret their
programs.

`lepton bench/compare.neu > docs/benchmarks.md` writes this page from the project
folder. It leaves out a language whose command is not installed.

The processor is an AMD Ryzen 7 8845HS w/ Radeon 780M Graphics.

- Lepton: `lepton 0.3.0`
- Lua: `Lua 5.4.7`
- Python: `Python 3.13.5`
- Ruby: `ruby 3.3.14`
- Perl: `perl 5.40.1`
- Node: `v22.23.4`

## Start

Print one line and exit.

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [0.34, 0.52, 8.6, 39, 0.96, 17]
```

Lepton 0.34, Lua 0.52, Python 8.6, Ruby 39, Perl 0.96, Node 17.

## Calls

Seven million calls that add up to fib(32).

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [107, 88, 169, 197, 604, 35]
```

Lepton 107, Lua 88, Python 169, Ruby 197, Perl 604, Node 35.

## Arithmetic

Ten million passes of a loop that adds a remainder.

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [62, 50, 269, 178, 352, 28]
```

Lepton 62, Lua 50, Python 269, Ruby 178, Perl 352, Node 28.

## Method calls

Six million calls that read a property through self.

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [109, 120, 150, 149, 434, 21]
```

Lepton 109, Lua 120, Python 150, Ruby 149, Perl 434, Node 21.

## Objects

One and a half million small objects, each used once and dropped.

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [91, 177, 191, 221, 561, 20]
```

Lepton 91, Lua 177, Python 191, Ruby 221, Perl 561, Node 20.

## Arrays

Push three million numbers, then add them up.

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [87, 95, 155, 209, 217, 84]
```

Lepton 87, Lua 95, Python 155, Ruby 209, Perl 217, Node 84.

## Maps

Count the words of a line forty thousand times.

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [47, 46, 54, 156, 40, 31]
```

Lepton 47, Lua 46, Python 54, Ruby 156, Perl 40, Node 31.

## Strings

Build 300000 strings, join them, split the result and change case.

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [71, 292, 63, 217, 89, 96]
```

Lepton 71, Lua 292, Python 63, Ruby 217, Perl 89, Node 96.

## Sort

300000 numbers from a fixed generator, in the order the library sorts them.

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [65, 86, 97, 86, 70, 120]
```

Lepton 65, Lua 86, Python 97, Ruby 86, Perl 70, Node 120.

## Closures

Make 300000 counters and call each three times.

```mermaid
xychart-beta
    x-axis [Lepton, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [35, 40, 60, 105, 133, 21]
```

Lepton 35, Lua 40, Python 60, Ruby 105, Perl 133, Node 21.

## Lepton against each language

- Lepton is faster than Lua in 7 of 10: start, method calls, objects, arrays, strings, sort and
  closures. Lua is faster in calls, arithmetic and maps.
- Lepton is faster than Python in 9 of 10: start, calls, arithmetic, method calls, objects,
  arrays, maps, sort and closures. Python is faster in strings.
- Lepton is faster than Ruby in every program.
- Lepton is faster than Perl in 9 of 10: start, calls, arithmetic, method calls, objects, arrays,
  strings, sort and closures. Perl is faster in maps.
- Lepton is faster than Node in 3 of 10: start, strings and sort. Node is faster in calls,
  arithmetic, method calls, objects, arrays, maps and closures.
