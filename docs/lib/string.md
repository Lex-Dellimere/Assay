# string

A string is a row of bytes that never changes. Every method returns a value and leaves the
string as it was. Indexes count bytes from 0.

`#s` is the number of bytes, `s[i]` is byte `i` as a number, `a + b` joins two strings,
`< <= > >=` order them by bytes, and `for (b in s)` visits each byte.

- `s.slice(from, to)` returns the bytes from index `from` up to `to`. `from` starts at 0 and
  `to` at the end when left out. A negative index counts from the end. An index past either
  end stops at that end.
- `s.find(part, from)` returns the index of the first `part` at or after `from`, or `nil`.
- `s.has(part)` is `true` when `part` is in the string.
- `s.starts(part)` and `s.ends(part)` test the two ends.
- `s.split(sep)` returns the pieces between each `sep`, with empty pieces kept. With `""` it
  returns one string for each byte. With no argument it splits at each run of white space and
  drops empty pieces.
- `s.trim()` drops white space at both ends.
- `s.upper()` and `s.lower()` change the letters a to z.
- `s.repeat(n)` joins `n` copies. `n` is a whole number from 0 up.
- `s.replace(old, new)` replaces each `old` from left to right. `old` cannot be empty.
- `s.bytes()` returns the bytes as an array of numbers.

`import "string"` gives the object that holds these methods, and one function more:

- `string.from_bytes(bytes)` makes a string from an array of numbers from 0 to 255.

## Example

```lepton
def string = import "string";

def title = fun (line: str): str -> {
    def words = line.trim().split();
    ret words.map(fun (w) -> w.slice(0, 1).upper() + w.slice(1).lower()).join(" ");
};

check title("  the QUICK fox ") == "The Quick Fox";
check fun (line: str) -> #title(line) <= #line;

printf("?\n", title("a small language"));
printf("?\n", "2026-12-13".split("-").map(num));
printf("?\n", string.from_bytes("abc".bytes().reverse()));
```
