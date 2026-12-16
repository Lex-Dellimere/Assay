# Architecture

The interpreter is written in Mettle. It builds to one static file of about 2.7 MB with no
dependency on a C library.

## Source layout

```mermaid
flowchart LR
  main["main.mettle<br/>command line, prompt"] ==> lib & compile & runtime
  embed["embed.mettle<br/>the interface for Mettle hosts"] ==> lib & compile & runtime
  lib["lib/<br/>core: modules only the language gives<br/>all: std modules of the command"]
  lib ==> runtime
  compile["compile/<br/>typing, layout, sizes, infer, cover, touch,<br/>fixed, bytecode, compiler, disasm"] ==> frontend & runtime
  frontend["frontend/<br/>token, lexer, ast, parser, format"] ==> common
  runtime["runtime/<br/>value, shape, heap, maps,<br/>natives, vm, check"] ==> common
  common["common/<br/>vec, interner, diag,<br/>files, numtext, near"]
```

`lib/array.as` is Assay text that the build embeds in the binary.

## Pipeline

```mermaid
flowchart LR
  source[".as text"] ==> lexer ==> parser ==> ast["node arena"]
  ast ==> uses["uses<br/>other files"] ==> macros["macros<br/>run at load"]
  macros ==> typing["typing<br/>types, tests, layouts"] ==> infer["infer<br/>kinds, cases"]
  infer ==> touch["touch<br/>var and world"] ==> compiler
  compiler ==> program["functions, constants,<br/>shapes, modules"]
  program ==> check["check pass"] ==> vm["run"]
```

The lexer marks each token that starts a line. The parser ends a statement at such a token,
unless the rules of [lines](reference.md#lines) say that the line goes on. It reads a `when`
that starts a statement with a statement in each arm, and makes it give a value when it ends
a block whose value is used.

A `when a, b` becomes one `when` whose arm tests compare each subject with its pattern, and
the arm keeps its patterns for the case check. A subject that is no name is read once into a
hidden `let`. `where` and `gives` on a function become `Needs` statements in the body: one
before it for the `where`, and for the `gives` a hidden `let` of the result, its `Needs` and
the return, at each `return` and at the end of the body. The parser records the first node of
each function, so that the nodes between it and the function node are the text of its body.

The parser stores every node in one arena. A node refers to its children by index, and a list
of children is a span of a shared array. The compiler compiles a module the first time a
`use` names it, so every file of a program is loaded before any line runs.

## Formatter

`frontend/format` walks the tokens of a file and the comments in the gaps between them. It
copies each one as it is written and decides only what stands in front of it: nothing, one
space, or a line break with an indent. It sorts a token by its first byte and its length, so a
token it does not know takes a space on each side. The indent comes from a stack of the open
brackets, each with the indent of the line that opened it. Before the text goes out, the lexer
reads it again, and its tokens must equal the tokens of the source and start the same lines.

## Compiler

The compiler emits stack bytecode for each function. An instruction holds an opcode, three
operands and the source line and column.

- A block opens a scope. A name of the top level outside any block takes a slot of the global
  array, any other a slot of its function's frame. Slots are never reused within a function.
- The top level names of a file are defined before its code is compiled, which lets a function
  use a name from further down.
- A name found in an enclosing function becomes an upvalue. When a block ends, an instruction
  closes the upvalues of the names a closure captured there, so each pass of a loop has its
  own.
- A string with `{expr}` parts compiles to its parts in order and one instruction that joins
  their texts in one block.
- A pattern compiles to one instruction that puts the items of an array on the stack, or one
  instruction for each name it reads from a record or a map, and a store for each name.
- A `for` loop has one instruction at its head that takes the first item or leaves, and one at
  its end that takes the next item and jumps back.
- Three passes merge pairs of instructions that no jump lands between. A local and a constant
  with an operator, a compare with a jump, an add with a store, a guard with a return, and a
  method lookup that keeps its receiver each become one instruction.
- Each top level statement is compiled for both the check pass and the run. A `let` runs in
  both, under a handler that sets it aside when a check cannot finish it. Any other statement
  is jumped over in the check pass, and a `check` is jumped over in the run.

A `Needs` statement compiles its test once and queues a second copy of the test after the code
of the function. In the second copy an instruction follows each call, field, item and name,
and it records the value that part gave. Each part of the test that no `and`, `or` or `not`
joins records its own value, and a comparison records the value of both sides. When the test is
false, the `Needs` instruction jumps to the second copy. The copy runs the test again and ends
in an `Unmet` instruction, which raises the error with a note that holds the source text and
value of each side of the last comparison that ran. A test that is true never reaches the copy,
so a passing test costs nothing more. A test that reads a top level `var`, reaches the world or
spawns has no copy, since running it twice could give another answer. A `check` gets the same copy
behind a `Gate` instruction. When the checker finds a claim false, it calls the claim again with a
flag set, the `Gate` jumps to the copy, and the note shows under the claim. When the checker calls
a function itself and the `where` of that call fails, it leaves the combination out and skips the
copy. When a call breaks a `gives` test, the checker keeps trying the rest of the combinations,
makes the first failing call smaller with up to 120 more calls, and looks for one fact about the
parameters that every failing call has and no passing call has.

## Macros

The parser keeps the byte span of each argument of a call. When a unit defines a macro or uses
a file that gives one, the compiler parses the file a second time and keeps only its `use`
statements, its types, its macros and the definitions they read, which `touch` finds. It
compiles that as a unit of its own, runs it in a machine of its own with a limit of fuel, and
calls a macro for each call outside the macros with the text of the arguments. The parser reads
the text it gives into the same node arena, every node of it at the place of the call, and the
nodes take the place of the call. A call that stood as a statement and gave several statements
becomes a block whose items join the list around it. The calls in the new nodes run in the next
round.

`touch` finds what each definition of the top level reads: a `var`, a function of the library
that reaches the world, or a `spawn`, directly or through other definitions. A `static`, a
`lazy` and a macro that touch any of them are load errors.

## Fixed code and builds

`fixed` walks each `fixed fn` after the kind pass and refuses what allocates or what it cannot
write. `assay build` keeps the tree of the main file, walks the whole file the same way and
writes one Mettle file: a runtime with the number text of the interpreter, a test function for
each type that narrows a type of bits, a function for each fixed function and `main` for the
top level. Every number is a float64 and every operator does what the machine does, so the
binary prints what the interpreter prints. Then it runs `mettle --build` with the target.

## Types

`typing` runs between the parser and the kind pass. It gives each guard a code that the
machine reads: a kind, or a type of the program's table. A table entry is a named type, a
record, a layout leaf, the sized `bytes(n)` and `[T; n]`, a `[T]` list or a `[K: V]` dict. A
type with a `where`, a record with a field that has a test, and a list or dict of such types
get a hidden function that runs the tests, which the compiler places in front of the unit's own
statements. The machine tests kinds itself and calls that function for the rest. A choice
adds a constant for each alternative and keeps its alternatives in the table of the program.

`infer` walks each unit and works out what each expression can be. It reports only what is
certain. For a `when` with subjects it asks `cover` whether some combination of the
alternatives of the choices and booleans that the subjects have is answered by no arm. A
function with a name at the top level that lacks a type for a parameter or its result is an
error of `typing`.

## Values

A value is one 64 bit word. A float64 is stored as it is. Every other kind is a quiet NaN with
a tag in the top 16 bits: nil and the booleans, a string id, an object id, a map id, a function
id or a built in id. The low 32 bits hold the id. A word below `0xFFF9000000000000` is a
number.

## Execution

```mermaid
flowchart TB
  stack["value stack<br/>frames of locals and temporaries"]
  loop["dispatch loop<br/>instruction, stack top and frame base in registers"]
  stack ==> loop
  loop ==> heap["heap<br/>objects, maps, strings, closures, upvalues"]
  loop ==> handlers["handler stack<br/>try and check pass"]
```

- A call checks the argument count and the kinds its guards name, then pushes a frame whose
  base is the callee slot plus one. A missing argument with a default holds a marker that the
  function replaces.
- The stack starts at 1024 values and doubles up to 1048576.
- A property read whose inline cache holds the receiver's shape runs inside the dispatch loop.
  A cache entry is a shape, the trait of the receiver, and the object and slot that hold the
  property. The caches reset after every collection.
- A global slot holds a marker until its definition runs. A read of the marker is a fault, or
  ends the function under check when the name is a `var`.
- An error is a value plus a kind: failure, fault, limit, or a check that needs the outside
  world. Unwinding looks for the innermost handler that takes that kind.

## The check pass

The pass runs the program's entry function with a flag set. In that mode output functions do
nothing, a function with an effect on the outside world ends the call under check, and each
call gets 200000 units of fuel and 1000 frames.

After the definitions have run, the checker reads the guards the compiler stored with each
function, builds the small values of each guard in the heap, and calls the function through
the same call path a program uses. The numbers and strings in the text of the function, which
the compiler kept with it, join the small values of the parameters that take them. The
combinations are visited with a stride that has no factor of their count, so that each
parameter changes from call to call. A call whose arguments break the `where` of the function
ends with its own kind of error, and the checker leaves that call out. It then runs each
`check`, clears the globals and the modules the pass loaded, and hands the machine to the run.

With `-c` the compiler adds a `Reach` instruction at the start of each `when` arm of a
function of the top level, and the pass runs without machine code, so that every call goes
through those instructions. The checker prints what became of each function and the arms that
no call reached.

## Records and maps

A record is an object of the heap with a shape and a property array. The shape of a record
type lists its field names in slot order and holds the type, so a test of a record type reads
one number. An array is an object with an item array.

A map keeps its entries in arrays in insertion order, with an open addressing index of entry
numbers over them. Removing an entry leaves a marker, and the map rebuilds when the markers
pile up. A map remembers the key and the entry of its last find until the next collection, so
`m[k] += 1` searches once.

Strings, arrays and maps find their methods through three trait objects built from native
functions when the machine starts. The array methods that take a function are Assay text,
compiled only for a program that names one of them. A function of a record's file whose first
parameter has the record type is a method of it, and so is each function of the array text for
arrays: `v.f(a)` calls `f(v, a)`.

## Memory

Objects, maps, closures, upvalues and strings made at run time live in pools addressed by id.
A string literal keeps its id in the program's table and is never collected.

A collection marks from the stack, the globals, the frames, the open upvalues, the loaded
modules and the traits, then frees what is unmarked. It runs when live objects pass 10922,
other cells pass 20000 or held bytes pass 1 MB, and then waits until the live amount doubles.

## Native code

After a program loads, `src/native/` walks each function a top level `let` binds. A function
that passes the test for numbers only becomes x86-64 code: numbers in xmm registers, locals in
the frame, direct calls between such functions. The code runs on its own stack.

```mermaid
flowchart LR
  call["call in the interpreter"] ==> stub["entry stub<br/>switches stacks"]
  stub ==> code["machine code"]
  code == result ==> call
  code -. "gives up" .-> again["the interpreter runs the call"]
```

Such a function writes nothing but its own locals, so running it twice cannot be seen.
Machine code never raises an error. Where the interpreter would raise one, on an `int` guard
that fails, a `when` with no true arm or calls nested too deep, it gives up and the
interpreter runs the call from the start and raises the error with its trace.

## Tasks

A task runs on a thread of a pool, with its own machine and heap. It
loads the program again and runs the definitions of the top level, the way the check pass
does. A value crosses between tasks as bytes that no heap owns. A channel is a queue of such
messages under one lock.

## Tests

```mermaid
flowchart LR
  unit["tests/*_test.mettle<br/>lexer, parser, format, near,<br/>compiler, runtime, vm"]
  programs["tests/programs/*.as<br/>assertions"]
  examples["examples/*.as<br/>expected output"]
  errors["tests/errors/*.as<br/>status and message"]
  cli["command line runs"]
  docs["tests/docs.as<br/>every example in the documents"]
  format["tests/format.as<br/>every file keeps its format"]
  unit & programs & examples & errors ==> mbuild["mbuild test<br/>debug and release"]
  cli & docs & format ==> mbuild
```
