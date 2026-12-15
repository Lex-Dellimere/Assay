# url

`def url = import "url";`

- `url.parse(text)` returns a map with the parts of a URL.
- `url.text(parts)` returns the URL that a map of parts stands for. It reads the same keys as
  `url.parse` gives and leaves out each part that is `nil` or missing.
- `url.escape(text)` returns the text with each byte but the letters, the digits and `-._~`
  written as `%` and two hex digits.
- `url.unescape(text)` returns the text with each `%` and two hex digits replaced by the byte.

A URL reads as `scheme://user@host:port/path?query#fragment`. The map of `url.parse` has these
keys, in this order:

- `"scheme"`, `"user"`, `"host"` and `"fragment"` are strings, or `nil` when the URL has no such
  part. `"user"` holds all the text before the `@`, a password included.
- `"port"` is a number from 0 to 65535, or `nil`.
- `"path"` is a string and is `""` when the URL has none.
- `"query"` is a map of names to values in the order of the URL. Names and values are unescaped,
  and a `+` stands for a space. A name without a `=` has the value `""`, and a name that
  repeats keeps its last value. `url.text` escapes each name and value, and writes a space as
  `%20`.

A host in square brackets, such as `[::1]`, keeps its brackets. The path, the user, the host and
the fragment keep their escapes as they were written. A text that starts with letters and a `:`
before any `/` has a scheme.

## Failures

`url.parse` and `url.unescape` raise a failure with the data `"syntax"` for a space or control
byte, a port that is not a number up to 65535, a host with more than one `@`, a `[` with no
`]`, and a `%` that no two hex digits follow. The message says which.

## Example

```assay
def url = import "url";

def parts = url.parse("http://ann@example.com:8080/search?q=a%20b&page=2#top");
printf("? ? ?\n", parts["host"], parts["port"], parts["path"]);
printf("? ?\n", parts["query"], parts["fragment"]);
parts["query"]["page"] = "3";
printf("?\n", url.text(parts));
printf("?\n", url.escape("tea & milk"));
printf("?\n", try url.parse("http://host:80x/") catch (e) e.message);
```
