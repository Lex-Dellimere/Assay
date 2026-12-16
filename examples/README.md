# Examples

Run one with `assay examples/NAME.as`. What each prints is in
`tests/golden/example_NAME/stdout`, and `mbuild test` checks it.

## Checks and types

- [average.as](average.as) keeps the empty list out with a type, so the division is always by a
  count above zero.
- [clamp.as](clamp.as) holds a `where` test on the arguments and a `gives` test on the result.
- [turnstile.as](turnstile.as) is a state machine over choices with every case answered.
- [rules.as](rules.as) is a firewall rule set made once at load with `static`, with a `lazy`
  count and a `check all` over every port.
- [terminal.as](terminal.as) is a card terminal that uses every check the loader runs: refined
  types, `where` and `gives`, a wire record with its laws, a `when` over every case, a `once`
  card hold, a `static` fee table and `check all` rules about money.

## Data on the wire

- [packet.as](packet.as) describes a game packet once and parses its bytes into a choice.
- [register.as](register.as) reads and writes a status register made of bit fields.
- [session.as](session.as) reads frames off the wire and moves a connection through its states.
- [frame.as](frame.as) reads three frames from one string, each with a body sized by its header
  and a crc that a `where` test checks.
- [inventory.as](inventory.as) restocks a typed map read from json.

## Devices and fixed code

- [driver.as](driver.as) drives a uart whose registers sit at an address of simulated memory,
  with `ro`, `wo`, `w1c` and `reset` fields.
- [checksum.as](checksum.as) computes a crc8 in fixed functions. `assay build
  examples/checksum.as` makes a native program that prints the same lines.
- [mandelbrot.as](mandelbrot.as) draws the Mandelbrot set with a function that runs as machine
  code.

## Memory and resources

- [lease.as](lease.as) takes buffer slots as `once` values that every path must give back.
- [requests.as](requests.as) handles each request inside `gc.region` and prints the heap counts
  with and without it.

## Code at load

- [names.as](names.as) uses a macro to write a choice and a function that names each
  alternative from one list of words.

## Tasks and channels

- [workers.as](workers.as) splits a sum over four tasks.
- [pipeline.as](pipeline.as) passes numbers through three tasks along two channels.

## Modules and hosts

- [bank.as](bank.as) uses `bank/account.as`, whose description file `bank/account.asd` says
  which names other files see.
- [host.mettle](host.mettle) is a Mettle program that runs Assay code and gives it a module of
  its own. It builds as `build/linux/release/host`.
- [hold.mettle](hold.mettle) keeps 2000 values across a call that collects, and releases them
  with `assay_release`. It builds as `build/linux/release/hold`.

## Records and the library

- [shapes.as](shapes.as) attaches functions to a record by its first parameter.
- [report.as](report.as) reads CSV text, keeps the rows whose code fits a pattern and adds up
  totals.
