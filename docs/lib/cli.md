# cli

`use cli`

- `cli.parse(args, spec)` reads an array of strings, such as `env.args()`, and returns a map.
- `cli.help(spec, name)` returns the help text for `spec`. `name` is the program name in the
  usage line and is `"program"` when left out.

`spec` maps the name of each option to its default. The kind of the default says how the
option reads:

- A boolean is a flag. `--verbose` sets it to `true`. `--verbose=false` and `--verbose=no` set
  it to `false`, and a flag with the default `true` can be turned off this way.
- A number takes a value, as `--count 3` or `--count=3`. The value must read as a number, with
  the same forms as `num`.
- A string takes a value the same way, and the result holds the text.
- `nil` takes a value like a string, and stays `nil` when the option is absent.

The result holds each name of `spec` with its value, in the order of `spec`, and then the key
`"rest"`. `"rest"` is an array of the arguments that are not options. A name in `spec` must
not be empty, start with `-`, hold `=`, a space or a byte above 126, or be `"rest"`, and `spec`
holds at most 255 names. A spec that breaks one of these rules, or holds another kind of
default, raises a fault.

An option starts with `--`. An option that repeats keeps its last value. A word that starts
with `-` does not become the value of the option before it, so write `--name=-x` for such a
value. A negative number such as `-4` and a lone `-` do count as values. Every argument
after a `--` belongs to `"rest"`. A word with a single `-` that is not a number, such as `-v`,
is an unknown option.

## Failures

`cli.parse` raises a failure with the data `"usage"` for an unknown option, for an option that
needs a value and has none, for a value that is not a number where the default is a number,
and for a value that is not a boolean after a flag. The message names the option, and for an
unknown option it suggests the closest name of `spec`. The module binds the `args` package of
the mbuild registry, and the message is the text of that package after `cli.parse: `.

## Reading arguments

```assay
use cli

let spec = ["verbose": false, "count": 1, "out": "a.txt", "tag": nil]

let words = ["--verbose", "--count", "3", "one", "--out=b.txt", "--", "--two"]
let got = cli.parse(words, spec)
print(got)
print(got["rest"])
print(cli.parse([], spec))
print(cli.parse(["--count=0x10", "--verbose=no"], spec)["count"])
```

```output
["verbose": true, "count": 3, "out": "b.txt", "tag": nil, "rest": ["one", "--two"]]
["one", "--two"]
["verbose": false, "count": 1, "out": "a.txt", "tag": nil, "rest": []]
16
```

- `let spec = ...` names four options. `verbose` is a flag, `count` a number, `out` a string with
  a default and `tag` a string that is `nil` until given.
- `cli.parse(words, spec)` reads `--verbose` as a flag and `--count 3` as a number. `"one"` is
  not an option, so it goes to `"rest"`. `--out=b.txt` sets a string. `--` ends the options, so
  `"--two"` goes to `"rest"` as it is. `print(got)` makes line 1, the whole map.
- `print(got["rest"])` makes line 2, the two words in the order they came.
- `print(cli.parse([], spec))` makes line 3. With no arguments the result holds the defaults and
  an empty `"rest"`.
- The last line reads `0x10` as the number 16, and `--verbose=no` is a flag set to `false`.

## Catching a failure

```assay
use cli

let spec = ["verbose": false, "count": 1, "out": "a.txt"]
fn run(args: [str]) -> any {
    try cli.parse(args, spec) catch e { [e.data, e.message] }
}

print(run(["--count", "many"]))
print(run(["--size", "9"]))
print(run(["--out"]))
print(run(["-v"]))
print(run(["--count", "-4", "-5"]))
```

```output
["usage", "cli.parse: invalid value 'many' for '--count'"]
["usage", "cli.parse: unknown option '--size'"]
["usage", "cli.parse: option '--out' needs a value"]
["usage", "cli.parse: unknown option '-v'"]
["verbose": false, "count": -4, "out": "a.txt", "rest": ["-5"]]
```

- `run` returns the data and the message of the failure, or the result when there is none.
- `--count many` is not a number, so line 1 names the value and the option.
- `--size` is no name of `spec`, so line 2 says so.
- `--out` is the last word and has no value, so line 3 says that it needs one.
- `-v` has a single `-`, which `spec` cannot name, so line 4 calls it unknown.
- `--count -4` reads `-4` as the value because it is a negative number. The word `-5` after it
  is no option, so it goes to `"rest"` and line 5 is a result.

## Help text

```assay
use cli
use io

let spec = ["verbose": false, "count": 1, "out": "a.txt", "tag": nil]

io.write(cli.help(spec))
io.write(cli.help([:], "tool"))
```

```output
Usage: program [OPTIONS] [ARGS...]

Arguments:
  [ARGS...]             the arguments that are not options

Options:
      --verbose         set when given
      --count <NUMBER>  a number [default: 1]
      --out <VALUE>     text [default: a.txt]
      --tag <VALUE>     text, nil when absent
Usage: tool [ARGS...]

Arguments:
  [ARGS...]  the arguments that are not options
```

- `cli.help(spec)` lists the arguments and one line per option with its default. The text ends
  with a line break, and `io.write` adds none.
- The first call names the program `"program"`. The options come in the order of `spec`.
- `cli.help([:], "tool")` has no options, so the text has no options section, and the usage line
  names the program `"tool"`.
