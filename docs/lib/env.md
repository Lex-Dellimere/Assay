# env

`use env`

- `env.get(name)` returns the value of an environment variable as a string, or `nil` when it is
  not set.
- `env.get_or(name, fallback)` returns the value of an environment variable, or `fallback` when
  it is not set.
- `env.has(name)` returns `true` when the variable is set, even when its value is empty.
- `env.list(prefix)` returns a map of name to value for every variable whose name starts with
  `prefix`. `prefix` may be left out to list every variable.
- `env.args()` returns the arguments after the program file, or after `-e CODE`, as an array of
  strings. They come from the `assay` command line and not from Mettle's `env_args`.

Each of these reads the world outside the program, so a `static` or a `lazy` cannot call them,
and the check pass sets aside a function that does.

A name that holds `=` or a NUL, or that is longer than 254 bytes, is never set, so `env.get`
gives `nil` for it. The module binds
[std env](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/env.mettle).

## Reading one variable

```assay
use env

let path = env.get("PATH")
print(type(path))
print(type(env.get_or("PATH", "none")))
print(env.has("PATH"))

let missing = "ASSAY_NO_SUCH_NAME"
print(env.get(missing))
print(env.get_or(missing, "fallback"))
print(env.has(missing))
print(env.get("A=B"))
```

```output
string
string
true
nil
fallback
false
nil
```

- `let path = env.get("PATH")` reads a variable that is set. `print(type(path))` makes output
  line 1, `"string"`.
- `print(type(env.get_or("PATH", "none")))` makes line 2. The variable is set, so the fallback
  is not used and the result is the same string.
- `print(env.has("PATH"))` makes line 3, `true`.
- `let missing = ...` names a variable that no machine sets.
- `print(env.get(missing))` makes line 4, `nil`.
- `print(env.get_or(missing, "fallback"))` makes line 5, the fallback.
- `print(env.has(missing))` makes line 6, `false`.
- `print(env.get("A=B"))` makes line 7. A name with `=` is never set, so the result is `nil`.

## Listing variables by prefix

```assay
use env

let found = env.list("ASSAY_NO_SUCH_PREFIX_")
print(type(found))
print(len(found))
```

```output
map
0
```

- `env.list("ASSAY_NO_SUCH_PREFIX_")` collects the variables whose names start with that text.
  No machine sets one, so the map is empty.
- `print(type(found))` makes line 1, `"map"`. The keys are variable names and the values are their
  values.
- `print(len(found))` makes line 2, the count of names found, `0`.

## Reading the arguments

```assay
use env

let args = env.args()
print(len(args))
for i, arg in args {
    print(i, arg)
}
```

```output
0
```

- `let args = env.args()` holds the arguments of the run as an array of strings.
- `print(len(args))` makes the only line of output, the count. The docs test runs the block
  with no arguments, so it is `0` and the loop body does not run.
- `for i, arg in args` visits each argument with its index, and `print(i, arg)` prints the two.

With the block saved as `show.as`, a shell run with two arguments prints their count and each
one:

```text
$ assay show.as one two
2
0 one
1 two
```
