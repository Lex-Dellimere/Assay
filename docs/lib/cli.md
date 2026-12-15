# cli

`def cli = import "cli";`

- `cli.parse(args, spec)` reads an array of strings, such as `os.args()`, and returns a map.

`spec` maps the name of each option to its default. The kind of the default says how the
option reads:

- A boolean is a flag. `--verbose` sets it to `true`.
- A number takes a value, as `--count 3` or `--count=3`. The value must read as a number.
- A string takes a value the same way, and the result holds the text.
- `nil` takes a value like a string, and stays `nil` when the option is absent.

The result holds each name of `spec` with its value, in the order of `spec`, and then the key
`"rest"`. `"rest"` is an array of the arguments that are not options. A name in `spec` must
not be empty, start with `-`, hold `=` or be `"rest"`.

An option starts with `--`. An option that repeats keeps its last value. A value may start with
`-`. An argument of one byte, such as `-`, is not an option. Every argument after a `--` belongs
to `"rest"`. An argument that starts with a single `-` and is longer than one
byte is an unknown option.

## Failures

`cli.parse` raises a failure with the data `"usage"` for an unknown option, for an option that
needs a value and has none, for a value that is not a number where the default is a number,
and for a value given to a flag. The message names the option.

## Example

```assay
def cli = import "cli";

def spec = ["verbose": false, "count": 1, "out": "a.txt"];
def run = fun (args) -> try cli.parse(args, spec) catch (e) e.message;

printf("?\n", run(["--verbose", "--count", "3", "one", "--out=b.txt", "--", "--two"]));
printf("?\n", run([]));
printf("?\n", run(["--count", "many"]));
printf("?\n", run(["--size", "9"]));
```
