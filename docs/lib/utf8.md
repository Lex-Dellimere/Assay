# utf8

`def utf8 = import "utf8";`

A string holds bytes. These functions read its bytes as UTF-8 text and count in code points.

- `utf8.valid(s)` is `true` when the bytes of `s` are well formed UTF-8. Overlong forms,
  surrogates and values above 1114111 are not.
- `utf8.count(s)` returns the number of code points in `s`.
- `utf8.points(s)` returns the code points of `s` as an array of numbers.
- `utf8.text(points)` returns the string that holds an array of code points.
- `utf8.slice(s, from, to)` returns the code points from index `from` up to `to`, with the
  index rules of [`s.slice`](string.md).

`utf8.text` raises a fault for an item that is not a whole number from 0 to 1114111, or that is
a surrogate from 55296 to 57343.

## Failures

`utf8.count`, `utf8.points` and `utf8.slice` raise a failure with the data `"encoding"` when
`s` is not well formed UTF-8. `utf8.valid` answers `false` for such text.

## Example

```assay
def utf8 = import "utf8";

def word = "na\xC3\xAFve \xE2\x82\xAC5";
printf("? bytes, ? points\n", #word, utf8.count(word));
printf("?\n", utf8.points(word));
printf("?\n", utf8.slice(word, 2, 3));
printf("?\n", utf8.slice(word, -2));
printf("?\n", utf8.text([104, 105, 8364]));
printf("? ?\n", utf8.valid("\xFF"), try utf8.count("\xFF") catch (e) e.data);
```
