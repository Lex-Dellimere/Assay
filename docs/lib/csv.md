# csv

`use csv`

- `csv.parse(text, sep)` returns the rows of the text as an array of arrays of strings.
- `csv.text(rows, sep)` returns the text of an array of arrays of strings, with each row ended
  by a line feed.

`sep` is one byte, `","` when left out. It cannot be `"`, a line feed or a carriage return.

A row ends at a line feed, at a carriage return, or at a carriage return and a line feed. The
last row needs no line break, and a final line break does not start another row. Empty text
holds no rows, and an empty line is a row with no fields. Rows may differ in length. A UTF-8
byte order mark at the start of the text is skipped.

A field starts with `"` when it holds a separator, a quote or a line break. A `"` inside it is
written twice, and the field ends at the first `"` that no other `"` follows. `csv.text` puts
quotes only around a field that needs them, which includes an empty field that is alone in its
row, so that it reads back as a row of one field.

Neither function reaches outside the program, so a `static` or a `lazy` can call them. The
module binds the [csv package](https://github.com/Lex-Dellimere/Csv), version 0.1.1, which
reads and writes RFC 4180.

## Mettle functions

The package has no function that turns a whole text into rows or rows into a text, so both
functions are a few lines over the reader and the writer.

- `csv.parse` opens `csv_reader_from_string` with the dialect `csv_dialect_rfc4180`, set to
  read no header row, to accept rows of any length and to turn an empty line into an empty
  record, and copies each record that `csv_read` gives into an array of strings.
- `csv.text` opens `csv_writer_new` with the dialect `csv_dialect`, set to end lines with a
  line feed, passes each field to `csv_write_field`, ends each row with `csv_write_end` and
  copies the result of `csv_writer_bytes`.

The other functions of the package, such as the dialects, the typed rows and the file readers,
are not part of the module. Its
[API reference](https://github.com/Lex-Dellimere/Csv/blob/main/docs/api.md) lists them.

## Failures

`csv.parse` raises a failure when the quoting is wrong: a quote is never closed, a quote
stands inside a field that did not start with one, or text follows the closing quote of a
field. Its `data` is the error text of the package, which gives the line and the column from 1
and the record and the field it found the fault in. Its message adds `csv.parse: ` in front.
For a quote that is never closed the place is the opening quote. A `sep` that is not one
byte, or that is `"`, a line feed or a carriage return, raises a failure with the data
`"usage"`.

```assay
use csv

print(try csv.parse("a,\"b\nc") catch e { e.data })
print(try csv.parse("ab\"c") catch e { e.message })
print(try csv.parse("\"a\"b") catch e { e.data })
```

```output
line 1, column 3 (record 1, field 2): quoted field is not closed
csv.parse: line 1, column 3 (record 1, field 1): quote inside an unquoted field
line 1, column 4 (record 1, field 1): unexpected data after a closing quote
```

The first `try` catches the open quote of the second field, which stands at column 3 of line 1.
The second gives the message of the failure for a quote inside the field `ab"c`. The third
gives the data for text after the closing quote of `"a"`.

These are faults, and no `try` catches them:

- an argument of the wrong type, such as a number where the text goes
- rows that are not an array of arrays of strings in `csv.text`

## Reading rows

```assay
use csv

let rows = csv.parse("name,note\nann,\"likes tea, milk\"\nbob,\"says \"\"hi\"\"\"\n")
print("{len(rows)} rows, the second note is {rows[1][1]}")
print(rows[2])
print(csv.parse("a;b;c", ";"))
```

```output
3 rows, the second note is likes tea, milk
["bob", "says \"hi\""]
[["a", "b", "c"]]
```

The text holds a header row and two rows of data, so `csv.parse` gives three rows. The quoted
note of `ann` holds a comma, and the quoted note of `bob` holds two doubled quotes that read
as one each. The last line splits at semicolons because `sep` is `";"`.

## Line breaks and empty lines

```assay
use csv

print(csv.parse("a,b\r\n1,2"))
print(csv.parse("a,,\n\nb"))
print(csv.parse("\"two\nlines\",x"))
print(len(csv.parse("")))
```

```output
[["a", "b"], ["1", "2"]]
[["a", "", ""], [], ["b"]]
[["two\nlines", "x"]]
0
```

The first text ends its first row with a carriage return and a line feed and has no break
after its last row. The second text holds a row of three fields, two of them empty, then an
empty line that is a row with no fields, then the row `b`. The third text holds a line feed
inside quotes, which stays in the field. Empty text holds no rows.

## Writing rows

```assay
use csv

print(csv.text([["id", "text"], ["1", "a, b"], ["2", "plain"]]).trim())
print(csv.text([["a", "b"], [], [""]]).replace("\n", "|"))
print(csv.text([["x;y", "z,w"]], ";").trim())
```

```output
id,text
1,"a, b"
2,plain
a,b||""|
"x;y";z,w
```

`csv.text` puts quotes around `a, b` because it holds a comma, and leaves `plain` bare. The
second call writes three rows: `a,b`, an empty row and a row of one empty field, which gets
quotes. The `replace` turns each line feed into a bar. The third call uses `";"` as the separator, so
the semicolon forces quotes and the comma does not.
