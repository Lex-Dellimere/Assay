# csv

`def csv = import "csv";`

- `csv.parse(text, sep)` returns the rows of the text as an array of arrays of strings.
- `csv.text(rows, sep)` returns the text of an array of arrays of strings, with each row ended
  by a line break.

`sep` is one byte, `","` when left out. It cannot be `"`, a line feed or a carriage return.

A row ends at a line feed, or at a carriage return and a line feed. The last row needs no line
break, and a final line break does not start another row. Empty text holds no rows, and an
empty line is a row of one empty field.

A field starts with `"` when it holds a separator, a quote or a line break. A `"` inside it is
written twice, and the field ends at the first `"` that no other `"` follows. `csv.text` puts
quotes only around a field that needs them, and ends its lines with a line feed.

## Failures

`csv.parse` raises a failure with the data `"syntax"` when a quote is never closed, when a
quote stands inside a field that did not start with one, and when text follows the closing
quote of a field. The message ends with the number of the line, counted from 1. For a quote
that is never closed it is the line where the field started.

## Example

```assay
def csv = import "csv";

def rows = csv.parse("name,note\nann,\"likes tea, milk\"\nbob,\"says \"\"hi\"\"\"\n");
printf("? rows, the second note is ?\n", #rows, rows[1][1]);
printf("?\n", rows[2]);
printf("?", csv.text([["id", "text"], ["1", "a, b"], ["2", "plain"]]));
printf("?\n", csv.parse("a;b;c", ";"));
printf("?\n", try csv.parse("a,\"b\nc") catch (e) e.message);
```
