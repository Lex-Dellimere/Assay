# Embedding

A Mettle program runs Assay code through `assay/embed`. It gives Assay its own modules with the
same calls that register the built in ones, and every task the code spawns gets them too.

A host depends on the `assay` package and imports `assay/embed`. A module function takes
a `NativeCall*`, reads its arguments with `str_arg`, `num_arg` and the other readers in
`assay/runtime/natives`, sets `c->out` and gives true, or sets an error and gives false.
[examples/host.mettle](../examples/host.mettle) is a full host.

## Functions

- `assay_new(setup: fn(Program*) -> void) -> Assay*` makes a machine with the core modules and
  the ones `setup` adds. Pass `&natives_std` from `assay/lib/all` for the modules the `assay`
  command has.
- `assay_limits(a: Assay*, fuel: int64, bytes: int64, depth: int32)` bounds each load, call and
  task. A 0 keeps that limit as it is.
- `assay_load(a: Assay*, name: string, src: string) -> bool` compiles, checks and runs a piece
  of code. It sees the pieces loaded before it.
- `assay_call(a: Assay*, name: string, args: Value*, argc: int32) -> bool` calls a function
  that a loaded piece defines at its top level.
- `assay_result(a: Assay*) -> Value` gives the value of the last call.
- `assay_text(a: Assay*, text: string) -> Value` makes a string value to pass as an argument.
- `assay_view(a: Assay*, v: Value) -> string` gives the text of a string value. It stays valid
  until the next load or call.

`v_num`, `as_num`, `v_bool`, `is_str` and the other value functions come from
`assay/runtime/value`. A failed load or call prints its error with its place to stderr.

## Registering a module

```mermaid
flowchart LR
  S[setup] -->|module_add| M[module host]
  S -->|member_fn| F[pure function]
  S -->|member_io| W[function that reaches the world]
  S -->|member_task| T[function that starts or waits for a task]
```

The member call tells the check pass what a function does. The check pass runs a pure function
while it checks a program and sets aside one that reaches the world.
