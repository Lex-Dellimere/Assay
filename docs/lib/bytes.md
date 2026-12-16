# bytes

`use bytes`

A string holds bytes, and these functions turn bytes into text and into numbers.

- `bytes.hex_encode(s)` returns the bytes of `s` as lower case hex text, two digits for each byte.
- `bytes.hex_decode(text)` returns the bytes that hex text stands for. It takes either case.
- `bytes.base64_encode(s)` returns the bytes of `s` as base 64 text with `=` padding.
- `bytes.base64_decode(text)` returns the bytes that base 64 text stands for. The text needs its
  padding, and the unused bits of its last digit must be 0.
- `bytes.pack(format, a, ...)` returns a string that holds the numbers `a, ...` as bytes.
- `bytes.unpack(format, s)` returns the numbers that the bytes of `s` hold, as an array.

## Formats

A format is words with spaces between them, and each word stands for one number. The integer
words are `u8 i8 u16 i16 u32 i32 u64 i64` and the float words `f32 f64`. The digits give the
size in bits, `u` is unsigned and `i` signed. A word of more than one byte is little endian,
and `be` after it makes it big endian, as in `u16be`.

`bytes.pack` raises a fault for a number that does not fit its word, for a number with a
fraction in an integer word, for a word that is not in the list and for a format that takes
more or fewer numbers than it was given. Each float word takes any number. `f32` rounds it.

`bytes.unpack` needs the string to be as long as the format. A `u64` or `i64` that is larger
than 9007199254740992 reads as the closest number.

## Failures

`bytes.hex_decode` and `bytes.base64_decode` raise a failure whose data is the message of
Mettle's std encoding:

- `"invalid hex digit"` and `"hex input must contain pairs of digits"` for hex.
- `"invalid base64 character"`, `"base64 length must be a multiple of four"`,
  `"invalid base64 padding"` and `"non-canonical base64 trailing bits"` for base 64.

`bytes.unpack` raises a failure with the data `"syntax"` when the string and the format differ
in length.

The four functions bind
[std encoding](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/encoding.mettle).

## Hex

```assay
use bytes

print(bytes.hex_encode("hi!"))
print(bytes.hex_decode("48656C6c6f"))
print(len(bytes.hex_decode("")))
print(try bytes.hex_decode("abc") catch e { e.data })
print(try bytes.hex_decode("zz") catch e { e.data })
```

```output
686921
Hello
0
hex input must contain pairs of digits
invalid hex digit
```

- `bytes.hex_encode("hi!")` makes line 1. The three bytes 0x68, 0x69 and 0x21 give six digits.
- `bytes.hex_decode("48656C6c6f")` makes line 2. Upper and lower case digits mix freely, and the
  five bytes spell `Hello`.
- `len(bytes.hex_decode(""))` makes line 3. Empty text holds no bytes.
- `bytes.hex_decode("abc")` has an odd number of digits, so line 4 is the data of the failure.
- `bytes.hex_decode("zz")` holds a letter that is no hex digit, so line 5 is the data of the
  failure.

## Base 64

```assay
use bytes

print(bytes.base64_encode("hi!"))
print(bytes.base64_encode("hi"))
print(bytes.base64_encode("h"))
print(bytes.base64_decode("aGk="))
print(try bytes.base64_decode("aGk") catch e { e.data })
print(try bytes.base64_decode("a!k=") catch e { e.data })
print(try bytes.base64_decode("aGl=") catch e { e.data })
```

```output
aGkh
aGk=
aA==
hi
base64 length must be a multiple of four
invalid base64 character
non-canonical base64 trailing bits
```

- `bytes.base64_encode("hi!")` makes line 1. Three bytes fill four digits and need no padding.
- `bytes.base64_encode("hi")` makes line 2. Two bytes leave one `=` of padding.
- `bytes.base64_encode("h")` makes line 3. One byte leaves two `=`.
- `bytes.base64_decode("aGk=")` makes line 4 and gives the two bytes back.
- `bytes.base64_decode("aGk")` is missing its padding, so line 5 is the data of the failure.
- `bytes.base64_decode("a!k=")` holds `!`, which is outside the alphabet, so line 6 is the data.
- `bytes.base64_decode("aGl=")` sets a bit in the last digit that the byte count leaves unused,
  so line 7 is the data.

## Packing numbers

```assay
use bytes

let header = bytes.pack("u8 u16be f32", 7, 4096, 0.5)
print(len(header), bytes.hex_encode(header))
print(bytes.unpack("u8 u16be f32", header))
```

```output
7 0710000000003f
[7, 4096, 0.5]
```

- `bytes.pack("u8 u16be f32", 7, 4096, 0.5)` writes one byte, two bytes in big endian order and
  four bytes of a `f32`, which makes 7 bytes.
- The first `print` shows the length and the hex of the bytes, which is line 1.
- `bytes.unpack` reads the three numbers back into an array, which is line 2.
