# regex

`def regex = import "regex";`

A pattern is a string that describes text. A match takes time in proportion to the length of
the text times the length of the pattern, whatever the pattern is.

- `regex.test(pattern, text)` is `true` when the pattern matches somewhere in the text.
- `regex.find(pattern, text, from)` returns the first match at or after the byte index `from`,
  or `nil` when there is none. `from` is 0 when left out.
- `regex.all(pattern, text)` returns an array of all the matches in order. No two overlap.
- `regex.replace(pattern, text, with)` returns the text with `with` in place of every match.
  In `with`, `$0` stands for the match, `$1` to `$9` for its groups and `$$` for a dollar sign.
- `regex.split(pattern, text)` returns an array of the pieces of the text between the matches.

A match is a map with four keys.

- `"start"` and `"end"` are byte indexes, and `text.slice(start, end)` is the match.
- `"text"` is the matched text.
- `"groups"` is an array with the text of each group, in the order of their opening brackets.
  A group that took no part in the match gives `nil`. `$1` in a replacement is `groups[0]`.

## Patterns

A pattern matches bytes. A backslash in an Assay string is written twice, so the pattern `\d+`
is the string `"\\d+"`.

- A byte that has no meaning of its own stands for itself. A backslash in front of a byte that
  is no letter and no digit makes it stand for itself, as in `\.` and `\\`.
- `.` matches any byte but a line break.
- `[abc]` matches one of the bytes listed and `[a-z]` a byte in that range. `[^abc]` matches
  any byte that is not listed.
- `\d` matches a digit, `\w` a letter, a digit or `_`, and `\s` a space, a tab or a line break.
  `\D`, `\W` and `\S` match the bytes that the small letter leaves out. All six work inside a
  class.
- `\n`, `\t` and `\r` match a line feed, a tab and a carriage return. `\xHH` matches the byte
  with that hex value.
- `^` holds at the start of the text and `$` at its end. `\b` holds at the edge of a word:
  between a `\w` byte and a byte that is no `\w` byte, or an end of the text. `\B` holds where
  `\b` does not.
- `(x)` is a group, and its text is kept with the match. `(?:x)` groups without keeping.
- `x|y` matches `x` or `y`.
- `x*` matches `x` any number of times, `x+` at least once and `x?` once or never. `x{3}`
  matches it 3 times, `x{3,}` 3 times or more and `x{3,5}` from 3 to 5 times. A count is at
  most 1000. A `{` that starts no count stands for itself.

The match that starts first wins. Among the matches with the same start, the left branch of
a `|` comes before the right one, and a repeat takes as many as it can and still let the rest
of the pattern match, as in Perl. A `?` after a repeat, as in `x*?` and `x{3,5}?`, makes it
take as few as it can.

A match can be empty. After an empty match, `all`, `replace` and `split` look for a match that
ends further on. `split` cuts at an empty match only between two bytes that no other match
has cut apart, so the empty pattern splits a text into its bytes.

The module keeps the last 8 patterns compiled.

## Failures

A pattern that cannot be read raises a failure with the data `"syntax"`. The message says what
is wrong and at which byte of the pattern, as in `nothing to repeat at byte 0`. A pattern that
is too large fails the same way. The limit is 10000 compiled steps, and fewer for a pattern
with many groups.

## Example

```assay
def regex = import "regex";

def line = "2026-12-13 ann@example.org paid 40 and then 2";

def date = regex.find("(\\d+)-(\\d+)-(\\d+)", line);
printf("? at ? to ?, groups ?\n", date["text"], date["start"], date["end"], date["groups"]);
printf("?\n", regex.test("^\\d{4}-", line));

for (amount in regex.all("\\b\\d+\\b", line.slice(11))) { printf("? ", amount["text"]); }
printf("\n?\n", regex.replace("(\\w+)@([\\w.]+)", line, "$1 at $2"));
printf("?\n", regex.split("\\s*,\\s*", "tea , milk,sugar"));
printf("?\n", try regex.test("(a", "a") catch (e) e.message);
```
