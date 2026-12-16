# string

A string is a row of bytes that never changes. Every method returns a value and leaves the
string as it was. Indexes count bytes from 0.

`len(s)` is the number of bytes, `s[i]` is byte `i` as a number, `a + b` joins two strings,
`< <= > >=` order them by bytes, and `for b in s` visits each byte.

- `s.slice(from, to)` returns the bytes from index `from` up to `to`. `from` starts at 0 and
  `to` at the end when left out. A negative index counts from the end. An index past either
  end stops at that end.
- `s.find(part, from)` returns the index of the first `part` at or after `from`, or `nil`. `from`
  starts at 0, and a negative `from` counts as 0.
- `s.has(part)` is `true` when `part` is in the string.
- `s.starts(part)` and `s.ends(part)` test the two ends.
- `s.split(sep)` returns the pieces between each `sep`, with empty pieces kept. With `""` it
  returns one string for each byte. With no argument it splits at each run of white space and
  drops empty pieces.
- `s.trim()` drops white space at both ends. White space is a space, a tab, a newline, a
  vertical tab, a form feed and a carriage return.
- `s.upper()` and `s.lower()` change ASCII letters only: the letters a to z and A to Z. They
  leave every other byte as it is, so the letters of other scripts and the letters with accents
  keep their case.
- `s.repeat(n)` joins `n` copies. `n` is a whole number from 0 up. The empty string repeated
  any number of times is the empty string.
- `s.replace(old, new)` replaces each `old` from left to right. `old` cannot be empty.
- `s.bytes()` returns the bytes as an array of numbers.

`use string` gives these methods as functions, and one function more:

- `string.from_bytes(bytes)` makes a string from an array of whole numbers from 0 to 255.

## Splitting and joining

```assay
let csv = "ada,,grace,"
let parts = csv.split(",")
print(parts)
print(len(parts))
print("a b  c".split(" "))
print("  a  b\tc\n".split())
print("abc".split(""))
print("".split(","))
print(parts.join("+"))
print("a-b-c".replace("-", "::"))
print("ab".repeat(3))
```

```output
["ada", "", "grace", ""]
4
["a", "b", "", "c"]
["a", "b", "c"]
["a", "b", "c"]
[""]
ada++grace+
a::b::c
ababab
```

- `csv.split(",")` cuts the string at each comma. The two commas side by side leave an empty
  piece between them, and the comma at the end leaves one after it. `print(parts)` makes output
  line 1 and `len(parts)` makes line 2, which counts the empty pieces.
- `"a b  c".split(" ")` cuts at each single space, so the two spaces leave an empty piece
  between `"b"` and `"c"`. Output line 3.
- `split()` with no argument cuts at each run of white space and drops empty pieces, so the
  leading spaces, the tab and the final newline leave no empty piece. Output line 4.
- `"abc".split("")` returns one string for each byte. Output line 5.
- `"".split(",")` returns an array that holds one empty string. Output line 6.
- `parts.join("+")` is a method of arrays. It puts `+` between the four pieces, and the two
  empty pieces leave `++` and a final `+`. Output line 7.
- `replace("-", "::")` swaps each `-` for `::`. Output line 8.
- `"ab".repeat(3)` joins three copies. Output line 9.

`replace` with an empty `old` and `repeat` with a negative count fault. The first gives this.

```text
example.as:2:19: error: string.replace: the text to replace is empty
   │
 2 │ print(line.replace("", "+"))
   │                   ^
  in top level (example.as:2)
```

`"-".repeat(0 - 2)` faults with `string.repeat: cannot repeat -2 times`. A repeat that would
make more than 1 GiB of text, or more than the memory limit allows, faults at once.

`find`, `has`, `split` and `replace` take time in proportion to the length of the string plus
the length of the part they look for, whatever the bytes are.

## Searching

```assay
let path = "src/lib/text.mettle"
print(path.find("/"))
print(path.find("/", 4))
print(path.find("z"))
print(path.find("/", 99))
print(path.find("", 19))
print(path.find("", 20))
print(path.has("lib"))
print(path.starts("src"))
print(path.ends(".as"))
print("".has(""))
```

```output
3
7
nil
nil
19
nil
true
true
false
true
```

- `path.find("/")` returns 3, the index of the first slash. Output line 1.
- `path.find("/", 4)` starts at index 4 and finds the second slash at 7. Output line 2.
- `path.find("z")` returns `nil` because no `z` is in the string. Output line 3.
- `path.find("/", 99)` starts past the end and returns `nil`. Output line 4.
- The string has 19 bytes. `path.find("", 19)` returns 19, because an empty part matches at
  every index up to the length. Output line 5.
- `path.find("", 20)` is past the length and returns `nil`. Output line 6.
- `has("lib")` is `true` because `lib` is in the string. Output line 7.
- `starts("src")` is `true` and `ends(".as")` is `false`, because the string ends in
  `.mettle`. Output lines 8 and 9.
- `"".has("")` is `true`, because an empty part is in every string. Output line 10.

`find` with an argument that is not a string faults. `path.find(47)` gives this.

```text
example.as:2:16: error: string.find: argument 1 must be a string, not number
   │
 2 │ print(path.find(47))
   │                ^
  in top level (example.as:2)
```

## Changing case and trimming

```assay
let raw = "\t Hello, World \n"
let clean = raw.trim()
print("[{clean}]")
print(clean.upper())
print(clean.lower())
let blank = "   ".trim()
print("[{blank}]")
print("café".upper())
print(len("café"))
```

```output
[Hello, World]
HELLO, WORLD
hello, world
[]
CAFé
5
```

- `raw` holds a tab, a space, `Hello, World`, a space and a newline. `trim()` drops the white
  space at both ends and keeps the inner space, and `clean` holds `Hello, World`.
- `print("[{clean}]")` puts brackets around the text so the ends show. Output line 1.
- `clean.upper()` and `clean.lower()` make output lines 2 and 3.
- `"   ".trim()` is the empty string, so the brackets in `print("[{blank}]")` close on nothing.
  Output line 4.
- `"café".upper()` changes `c`, `a` and `f` and leaves `é` as it is, because `é` is not a
  letter from a to z. Output line 5.
- `len("café")` is 5, because `é` takes two bytes. Output line 6.

## Slicing and bytes

```assay
use string

let word = "assay"
print(word.slice(1, 3))
print(word.slice(2))
print(word.slice(-2))
print(word.slice(1, -1))
print(word.slice(3, 99))
print("[{word.slice(7)}]")
print("[{word.slice(3, 1)}]")
let codes = word.bytes()
print(codes)
print(word[0])
print(string.from_bytes(codes.slice(0, 3)))
print(string.from_bytes([72, 105]))
print("[{string.from_bytes([])}]")
```

```output
ss
say
ay
ssa
ay
[]
[]
[97, 115, 115, 97, 121]
97
ass
Hi
[]
```

- `use string` makes the function `string.from_bytes` available. The methods need no `use`.
- `word.slice(1, 3)` returns the bytes at indexes 1 and 2. Output line 1.
- `word.slice(2)` runs to the end. Output line 2.
- `word.slice(-2)` counts from the end and returns the last two bytes. Output line 3.
- `word.slice(1, -1)` drops the first and the last byte. Output line 4.
- `word.slice(3, 99)` stops at the end of the string. Output line 5.
- `word.slice(7)` starts past the end and gives an empty string. Output line 6.
- `word.slice(3, 1)` ends before it starts and gives an empty string. Output line 7.
- `word.bytes()` returns an array with one number for each byte. Output line 8.
- `word[0]` is the number of the first byte. Output line 9.
- `codes.slice(0, 3)` is the array slice of the first three numbers, and `from_bytes` turns
  them into the string `ass`. Output line 10.
- `string.from_bytes([72, 105])` makes `Hi`. Output line 11.
- `string.from_bytes([])` makes the empty string. Output line 12.

`from_bytes` faults on an item that is not a whole number from 0 to 255, and the message gives
the index and the value of the item. `string.from_bytes([72, 300])` gives this.

```text
example.as:3:24: error: string.from_bytes: item 1 must be a whole number from 0 to 255, not 300
   │
 3 │ print(string.from_bytes([72, 300]))
   │                        ^
  in top level (example.as:3)
```
