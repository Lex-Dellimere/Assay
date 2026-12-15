# Benchmarks

Ten programs, each written the same way in every language. The source is in
[`bench/`](../bench). Each program runs five times and the best wall time counts.
The start program runs fifty times. Assay runs its check pass in every run.

All times are in milliseconds.

Node compiles the code it runs most to machine code. Assay compiles the functions
that only compute with numbers, which the calls and arithmetic programs are made of.
The other four interpret their programs.

`assay bench/compare.as > docs/benchmarks.md` writes this page from the project
folder. It leaves out a language whose command is not installed.

The processor is an AMD Ryzen 7 8845HS w/ Radeon 780M Graphics.

The versions are Assay 0.4.0, Lua 5.4.7, Python 3.13.5, Ruby 3.3.14, Perl 5.40.1 and Node
22.23.4.

## Start

Print one line and exit.

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [0.3, 0.53, 8.87, 40, 1, 18]
```

Assay 0.3, Lua 0.53, Python 8.87, Ruby 40, Perl 1, Node 18.

## Calls

Seven million calls that add up to fib(32).

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [14, 91, 183, 204, 639, 39]
```

Assay 14, Lua 91, Python 183, Ruby 204, Perl 639, Node 39.

## Arithmetic

Ten million passes of a loop that adds a remainder.

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [11, 52, 288, 179, 370, 30]
```

Assay 11, Lua 52, Python 288, Ruby 179, Perl 370, Node 30.

## Method calls

Six million calls that read a field through a method of a record.

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [113, 127, 155, 158, 446, 22]
```

Assay 113, Lua 127, Python 155, Ruby 158, Perl 446, Node 22.

## Objects

One and a half million small objects, each used once and dropped.

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [98, 189, 202, 252, 599, 23]
```

Assay 98, Lua 189, Python 202, Ruby 252, Perl 599, Node 23.

## Arrays

Push three million numbers, then add them up.

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [94, 100, 161, 232, 235, 96]
```

Assay 94, Lua 100, Python 161, Ruby 232, Perl 235, Node 96.

## Maps

Count the words of a line forty thousand times.

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [52, 53, 64, 176, 44, 34]
```

Assay 52, Lua 53, Python 64, Ruby 176, Perl 44, Node 34.

## Strings

Build 300000 strings, join them, split the result and change case.

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [77, 326, 68, 226, 97, 104]
```

Assay 77, Lua 326, Python 68, Ruby 226, Perl 97, Node 104.

## Sort

300000 numbers from a fixed generator, in the order the library sorts them.

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [72, 94, 110, 95, 83, 144]
```

Assay 72, Lua 94, Python 110, Ruby 95, Perl 83, Node 144.

## Closures

Make 300000 counters and call each three times.

```mermaid
xychart-beta
    x-axis [Assay, Lua, Python, Ruby, Perl, Node]
    y-axis "milliseconds"
    bar [41, 45, 68, 116, 141, 23]
```

Assay 41, Lua 45, Python 68, Ruby 116, Perl 141, Node 23.

## Assay against each language

- Assay is faster than Lua in every program.
- Assay is faster than Python in 9 of 10: start, calls, arithmetic, method calls, objects, arrays,
  maps, sort and closures. Python is faster in strings.
- Assay is faster than Ruby in every program.
- Assay is faster than Perl in 9 of 10: start, calls, arithmetic, method calls, objects, arrays,
  strings, sort and closures. Perl is faster in maps.
- Assay is faster than Node in 6 of 10: start, calls, arithmetic, arrays, strings and sort. Node
  is faster in method calls, objects, maps and closures.
