# utf8

`use utf8`

A string holds bytes. These functions read its bytes as UTF-8 text. A code point is a whole
number from 0 to 1114111, and the surrogates from 55296 to 57343 are not code points. A byte
index counts bytes from 0, and a code point index counts whole code points from 0.

## Functions

- `utf8.span(s, i)` returns the number of bytes, from 1 to 4, of the code point that starts at
  byte `i` of `s`. It returns 1 for a byte that starts no well formed code point and for an
  `i` outside `s`.
- `utf8.at(s, i)` returns the code point that starts at byte `i` of `s`. It returns 65533, the
  replacement character, for a byte that starts no well formed code point and for an `i`
  outside `s`.
- `utf8.count(s)` returns the number of code points in `s`. Each byte of a part that is not
  well formed counts as one.
- `utf8.valid(s)` is `true` when the bytes of `s` are well formed UTF-8. Overlong forms,
  surrogates and values above 1114111 are not.
- `utf8.offset(s, index)` returns the byte index where code point number `index` starts. It
  returns the length of `s` when `index` is the count of code points or more, and 0 when
  `index` is 0 or less.
- `utf8.len(point)` returns the number of bytes, from 1 to 4, that hold `point`. A number that
  is no code point gives 3, the length of 65533.
- `utf8.encode(point)` returns the bytes of `point` as an array of numbers. A number that is no
  code point gives the bytes of 65533.
- `utf8.string(point)` returns the string that holds `point`. A number that is no code point
  gives the string of 65533.
- `utf8.points(s)` returns the code points of `s` as an array of numbers.
- `utf8.text(points)` returns the string that holds an array of code points.
- `utf8.slice(s, from, to)` returns the code points from index `from` up to `to`, with the
  index rules of [`s.slice`](string.md).

Every function here is pure: it reads its arguments and touches nothing else.

## Mettle functions

`utf8.span`, `utf8.at`, `utf8.count`, `utf8.valid`, `utf8.offset`, `utf8.len`, `utf8.encode`
and `utf8.string` follow the Mettle function of the same name with the prefix `utf8_`. The
Mettle source holds the exact rules of each form. `utf8.encode` and `utf8.string` pass Mettle a
buffer of 4 bytes and give back what it writes.

`utf8.points`, `utf8.text` and `utf8.slice` have no Mettle counterpart and keep their own code.

- [std/utf8.mettle](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/utf8.mettle)
  holds all eight Mettle functions.

## Errors

`utf8.points` and `utf8.slice` raise a failure with the data `"encoding"` when `s` is not well
formed UTF-8. The Mettle functions have no error: they read a malformed byte as one unit, so
`utf8.valid` answers `false` and `utf8.count`, `utf8.span`, `utf8.at` and `utf8.offset` go on.

These are faults, and no `try` catches them:

- an argument of the wrong type, such as text where a number goes, or a number with a fraction
  where a whole number goes
- an index or a code point of 9.2e18 or more in size
- an item of the array in `utf8.text` that is not a whole number from 0 to 1114111, or that is a
  surrogate from 55296 to 57343

## Reading text by byte and by code point

```assay
use utf8

let word = "na\xC3\xAFve \xE2\x82\xAC5"
print("{len(word)} bytes, {utf8.count(word)} points")
print(utf8.valid(word), utf8.valid("\xFF"))
print(utf8.span(word, 0), utf8.span(word, 2), utf8.span(word, 7))
print(utf8.at(word, 2), utf8.at(word, 7))
print(utf8.at(word, 3), utf8.at(word, 99))
print(utf8.offset(word, 3), utf8.offset(word, 6), utf8.offset(word, 99))

var at = 0
var points = []
for at < len(word) {
    points.push(utf8.at(word, at))
    at += utf8.span(word, at)
}
print(points)
```

```output
11 bytes, 8 points
true false
1 2 3
239 8364
65533 65533
4 7 11
[110, 97, 239, 118, 101, 32, 8364, 53]
```

`word` holds `naïve €5`. The letter `ï` takes 2 bytes and the euro sign takes 3, so the text has 11
bytes and 8 code points.

- Output line 2 prints `true` for `word` and `false` for the single byte `\xFF`.
- `utf8.span(word, 0)` is 1 for the letter `n`. `utf8.span(word, 2)` is 2 for `ï`, which
  starts at byte 2. `utf8.span(word, 7)` is 3 for the euro sign.
- `utf8.at(word, 2)` is 239, the code point of `ï`, and `utf8.at(word, 7)` is 8364, the
  euro sign.
- Byte 3 is the second byte of `ï`, so `utf8.at(word, 3)` is 65533. Byte 99 is outside the
  text and also gives 65533.
- `utf8.offset(word, 3)` is 4: three code points, `n`, `a` and `ï`, take the first 4 bytes.
  `utf8.offset(word, 6)` is 7, where the euro sign starts. Index 99 is past the end, so the
  result is the length, 11.
- The loop starts at byte 0, reads the code point there with `utf8.at` and moves on by
  `utf8.span` bytes. It builds the same 8 code points that `utf8.points(word)` gives.

## Writing a code point

```assay
use utf8

print(utf8.len(65), utf8.len(233), utf8.len(8364), utf8.len(128512))
print(utf8.encode(233))
print(utf8.encode(8364))
print(utf8.string(8364))
print(utf8.string(104) + utf8.string(105))
print(utf8.len(55296), utf8.encode(55296), utf8.string(1114112) == "\xEF\xBF\xBD")
print(utf8.string(-1) == utf8.string(65533))
```

```output
1 2 3 4
[195, 169]
[226, 130, 172]
€
hi
3 [239, 191, 189] true
true
```

- Output line 1 prints the bytes that each code point takes: 1 for `A`, 2 for `é`, 3 for the euro
  sign and 4 for an emoji.
- `utf8.encode(233)` is the array `[195, 169]`, the two bytes of `é`. `utf8.encode(8364)` is the
  three bytes of the euro sign.
- `utf8.string(8364)` is the euro sign as a string, and two calls added together spell `hi`.
- 55296 is a surrogate and no code point, so `utf8.len` gives 3 and `utf8.encode` gives the bytes
  of 65533, which are 239, 191 and 189. The string for 1114112 is the same three bytes.
- A negative number is no code point either, so `utf8.string(-1)` is the string of 65533.

## Malformed text

```assay
use utf8

let bad = "a\xFF\xC3"
print(utf8.valid(bad), utf8.count(bad))
print(utf8.span(bad, 1), utf8.at(bad, 1), utf8.at(bad, 2))
print(utf8.valid("\xC0\x80"), utf8.count("\xC0\x80"))
print(try utf8.points(bad) catch e { e.data })
print(try utf8.slice(bad, 0, 2) catch e { e.message })
```

```output
false 3
1 65533 65533
false 2
encoding
utf8.slice: the text is not UTF-8
```

- `bad` holds `a`, the byte `\xFF` and the byte `\xC3`, which opens a 2 byte form that the text
  never finishes. `utf8.valid` is `false`, and `utf8.count` gives 3 because each bad byte counts
  as one.
- `utf8.span(bad, 1)` is 1 and `utf8.at(bad, 1)` is 65533. The cut byte at index 2 also reads as
  65533.
- `"\xC0\x80"` is an overlong form of 0, which is not well formed, so it counts as 2 units.
- `utf8.points(bad)` raises a failure. The first `try` catches it and gives its `data`,
  `encoding`. The second catches the failure of `utf8.slice` and gives its `message`, which is
  the function name and the error text.

## Code points as an array and a string

```assay
use utf8

let word = "na\xC3\xAFve \xE2\x82\xAC5"
print(utf8.points(word))
print(utf8.text([104, 105, 8364]))
print(utf8.slice(word, 2, 3))
print(utf8.slice(word, -2))
print(utf8.slice(word, 6, 7))
```

```output
[110, 97, 239, 118, 101, 32, 8364, 53]
hi€
ï
€5
€
```

- `utf8.points(word)` gives the 8 code points of `word` as numbers.
- `utf8.text([104, 105, 8364])` joins three code points into the string `hi€`.
- `utf8.slice(word, 2, 3)` takes code point 2, the letter `ï`. Its indexes count code points,
  where `utf8.at` and `utf8.span` count bytes.
- `utf8.slice(word, -2)` takes the last two code points, the euro sign and `5`.
- `utf8.slice(word, 6, 7)` takes code point 6, the euro sign.
