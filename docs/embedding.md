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
- `assay_release(a: Assay*)` lets the machine free every value that `assay_result` and
  `assay_text` gave out. The host must not use those values after it.
- `assay_view(a: Assay*, v: Value) -> string` gives the text of a string value. It stays valid
  until the next load or call.

A value from `assay_result` or `assay_text` stays valid across later loads and calls until the
host calls `assay_release`, so a host that makes many values releases them once it is done.
[examples/hold.mettle](../examples/hold.mettle) keeps 2000 values across a call that collects.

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

## A host from top to bottom

[examples/host.mettle](../examples/host.mettle) gives Assay code a module named `host` with one
function, loads a piece of Assay code and calls two of its functions. It starts with its imports.

```mettle
import "std/io";
import "assay/compile/bytecode";
import "assay/embed";
import "assay/runtime/heap";
import "assay/runtime/natives";
import "assay/runtime/value";
```

- `std/io` gives `println`.
- `assay/compile/bytecode` gives `Program`, `NativeCall`, `module_add` and `member_fn`.
- `assay/embed` gives `assay_new`, `assay_load`, `assay_call`, `assay_result` and `assay_text`.
- `assay/runtime/heap` gives `str_new_text`, which makes a string value on the heap.
- `assay/runtime/natives` gives `str_arg`, which reads a string argument.
- `assay/runtime/value` gives `Value`, `v_num` and `as_num`.

### The native function

```mettle
fn shout(c: NativeCall*) -> bool {
  var text = "";
  if (!str_arg(c, 0, &text)) {
    return false;
  }
  c->out = str_new_text(c->heap, "{text}!");
  return true;
}
```

- `fn shout(c: NativeCall*) -> bool` is the shape of every module function. `c` holds the
  arguments of the call, the heap and the slot for the result. The result `true` means the call
  worked and `false` means it set an error.
- `var text = "";` makes the string that receives the argument.
- `str_arg(c, 0, &text)` reads argument 0 as a string into `text`. It gives false when the
  argument is not a string, and `shout` gives false too.
- `str_new_text(c->heap, "{text}!")` builds a new string value that is the text with a `!`
  added. `{text}` interpolates the variable in a Mettle string.
- `c->out = ...` stores that value as the result of the Assay call.
- `return true;` ends the call without an error.

### The setup function

```mettle
fn setup(p: Program*) {
  module_add(p, "host");
  member_fn(p, "shout", &shout, 1, 1);
}
```

- `module_add(p, "host")` adds a module named `host`. Assay code reaches it with `use host`.
- `member_fn(p, "shout", &shout, 1, 1)` adds `shout` to that module as a pure function, so
  the check pass may run it while it checks a program. The last two numbers are the fewest and
  the most arguments it takes. A call with another count fails with an error that names the
  function. `ANY_ARGS` as the most allows any number.

`assay_new` calls `setup` on the machine of the host. Every worker machine that runs a task
calls it again on its own program, so `setup` keeps no state between calls.

### The Assay code

```mettle
const CODE: string = "use host\n"
  + "fn area(w: num, h: num) -> num {{ w * h }\n"
  + "fn greet(name: str) -> str {{ host.shout(\"hello \" + name) }\n"
  + "fn apart(name: str) -> str {{ spawn greet(name).wait() }\n";
```

`{{` in a Mettle string is a literal `{`. The three lines of text join into this Assay code.

```text
use host
fn area(w: num, h: num) -> num { w * h }
fn greet(name: str) -> str { host.shout("hello " + name) }
fn apart(name: str) -> str { spawn greet(name).wait() }
```

- `use host` makes the module of the host visible to the code.
- `area` multiplies its two arguments and gives the product.
- `greet` joins `"hello "` and the name and gives the text to `host.shout`, which adds the `!`.
- `apart` starts `greet` as a task with `spawn` and waits for its value with `.wait()`.

### Main

```mettle
fn main() -> int32 {
  var a: Assay* = assay_new(&setup);
  if (!assay_load(a, "game", CODE)) {
    return 1;
  }
  var args: Value[2];
  args[0] = v_num(6.0);
  args[1] = v_num(7.0);
  if (!assay_call(a, "area", &args[0], 2)) {
    return 1;
  }
  println("area {as_num(assay_result(a))}");
  args[0] = assay_text(a, "world");
  if (!assay_call(a, "apart", &args[0], 1)) {
    return 1;
  }
  println(assay_view(a, assay_result(a)));
  return 0;
}
```

- `assay_new(&setup)` makes the machine. It has the core modules and `host`.
- `assay_load(a, "game", CODE)` compiles, checks and runs the code under the name `game`. That
  defines `area`, `greet` and `apart`. When it fails the error is already on stderr and `main`
  gives 1.
- `var args: Value[2];` holds the arguments of a call.
- `args[0] = v_num(6.0);` and `args[1] = v_num(7.0);` make two number values.
- `assay_call(a, "area", &args[0], 2)` calls `area` with those two values. The result stays in
  the machine.
- `println("area {as_num(assay_result(a))}")` reads the result as a number and prints it. The
  product 42 prints as `42.0`.
- `args[0] = assay_text(a, "world");` replaces the first argument with a string value.
- `assay_call(a, "apart", &args[0], 1)` calls `apart` with that one argument.
- `println(assay_view(a, assay_result(a)))` gets the text of the result string and prints it.
- `return 0;` ends the program with status 0.

Running `build/linux/release/host` prints two lines.

```output
area 42.0
hello world!
```

## What a call to apart does

`spawn` hands `greet` to a worker machine. The worker has no program yet, so it builds one with
`setup` and compiles the pieces the host loaded.

```mermaid
sequenceDiagram
  participant H as host main
  participant A as main machine
  participant W as worker machine
  H->>A: assay_call("apart", "world")
  A->>W: spawn greet("world")
  W->>W: call setup, build program with module host
  W->>W: compile the piece "game"
  W->>W: run greet, host.shout("hello world") gives "hello world!"
  W-->>A: result "hello world!"
  A-->>H: assay_result gives "hello world!"
```

`assay_load` records each piece it compiles with `tasks_piece`, and that is how the worker gets
the code of `game`. `assay_call` returns when `.wait()` has the value from the worker.

## Errors

`assay_load` and `assay_call` return false when something goes wrong and print the error to
stderr.

A load can fail in three places. A syntax or type error stops `compile_more` before anything
runs. An error found by the check pass stops the load before the code runs. A fault while the
code runs at the top level of the piece makes `vm_run` give false. In each case `assay_load`
gives false.

`assay_call` fails in two ways.

- No loaded piece defines the function, or the name is not a function. The call prints this
  line and gives false.

  ```text
  assay: no loaded piece defines the function NAME
  ```

  `NAME` is the name that was passed. Only top level functions of loaded pieces count.
- The function runs and faults. `vm_report` prints the error, `assay_call` clears the error of
  the machine and gives false.

The host decides what to do with false. `host.mettle` returns 1 from `main`.
