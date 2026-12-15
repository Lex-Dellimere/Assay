# bytes

`def bytes = import "bytes";`

A string holds bytes, and these functions turn bytes into text and into numbers.

- `bytes.hex(s)` returns the bytes of `s` as lower case hex text, two digits for each byte.
- `bytes.unhex(text)` returns the bytes that hex text stands for. It takes either case.
- `bytes.base64(s)` returns the bytes of `s` as base 64 text with `=` padding.
- `bytes.unbase64(text)` returns the bytes that base 64 text stands for. The text needs its
  padding.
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

`bytes.unhex` and `bytes.unbase64` raise a failure with the data `"syntax"` for text that
holds a digit or a letter outside the alphabet, for hex of odd length and for base 64 with
wrong padding. `bytes.unpack` raises the same failure when the string and the format differ in
length.

## Example

```assay
def bytes = import "bytes";

printf("? ?\n", bytes.hex("hi!"), bytes.base64("hi!"));
printf("? ?\n", bytes.unhex("686921"), bytes.unbase64("aGkh"));

def header = bytes.pack("u8 u16be f32", 7, 4096, 0.5);
printf("? ?\n", #header, bytes.hex(header));
printf("?\n", bytes.unpack("u8 u16be f32", header));
printf("?\n", try bytes.unhex("abc") catch (e) e.message);
```
