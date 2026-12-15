# Examples

Run one with `assay examples/NAME.as`.

## Checks and types

- [average.as](average.as) keeps the empty list out with a type.
- [clamp.as](clamp.as) holds a test on the arguments and one on the result of a function.
- [turnstile.as](turnstile.as) is a state machine over choices, with every case answered and
  checks that hold for every state.
- [mandelbrot.as](mandelbrot.as) draws the Mandelbrot set with a function that runs as
  machine code.

## Tasks and channels

- [workers.as](workers.as) splits a sum over four tasks.
- [pipeline.as](pipeline.as) passes numbers through three tasks along two channels.

## Library

- [report.as](report.as) reads CSV text, filters rows with a pattern and adds up totals.
- [words.as](words.as) counts the words of a text with a map.
- [sort.as](sort.as) sorts numbers, and words by their length.

## Describing data

- [packet.as](packet.as) describes a game packet once and gets its encode, its decode and a method.
- [register.as](register.as) reads and writes a status register made of bit fields.
- [inventory.as](inventory.as) restocks a typed map read from json, with a function whose result
  keeps a promise written with `gives`.
- [session.as](session.as) reads frames off the wire and moves a connection through its
  states, with every state answering every kind of frame.
- [frame.as](frame.as) reads three frames from one string, with a body whose size comes from the
  header and a crc that a `where` test checks.

## Language

- [fib.as](fib.as) and [primes.as](primes.as) use functions and loops.
- [counter.as](counter.as) keeps state in a closure.
- [shapes.as](shapes.as) attaches functions to a record by its first parameter.
