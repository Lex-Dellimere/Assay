# the csv module reads and writes comma separated values

let csv = import "csv"

fn rows(text: str, sep: str = ",") -> array
    where len(sep) == 1 and sep != "\"" and sep != "\n" and sep != "\r"
{ csv.parse(text, sep) }
fn joined(grid: [array]) -> str { grid.map(fn (row) { row.join("|") }).join("/") }

assert(joined(rows("a,b\n1,2\n")) == "a|b/1|2", "Expected two rows")
assert(joined(rows("a,b\n1,2")) == "a|b/1|2", "Expected a last row with no line break")
assert(joined(rows("a,b\r\n1,2\r\n")) == "a|b/1|2", "Expected CRLF line breaks")
assert(
    len(rows("")) == 0 and len(rows("a")) == 1 and len(rows("a\n")) == 1,
    "Expected row counts"
)
assert(joined(rows("a,\n,b\n,")) == "a|/|b/|", "Expected empty fields")
assert(joined(rows("a\n\nb")) == "a//b", "Expected a blank line to be a row of one empty field")
assert(joined(rows("\n")) == "" and len(rows("\n")) == 1, "Expected one empty row")
assert(joined(rows("\"a,b\",c")) == "a,b|c", "Expected a quoted separator")
assert(rows("\"say \"\"hi\"\"\"")[0][0] == "say \"hi\"", "Expected doubled quotes")
assert(rows("\"\"")[0][0] == "" and rows("\"\"\"\"")[0][0] == "\"", "Expected quotes only")
let broken = rows("x,\"l1\nl2\",y\nz")
assert(broken[0][1] == "l1\nl2" and len(broken) == 2, "Expected a break inside quotes")
assert(rows("\"a\r\nb\"")[0][0] == "a\r\nb", "Expected a CRLF kept inside quotes")
assert(joined(rows("\"a\"\r\nb")) == "a/b", "Expected CRLF after a quoted field")
assert(joined(rows("a;b;\"c;d\"", ";")) == "a|b|c;d", "Expected another separator")
assert(joined(rows("a\tb", "\t")) == "a|b", "Expected a tab separator")
assert(joined(rows("a,b", "|")) == "a,b", "Expected a comma to be plain text")
assert(rows(" a , b ")[0][1] == " b ", "Expected spaces to stay")
assert(rows("a\rb")[0][0] == "a\rb", "Expected a lone CR to stay")

assert(csv.text([["a", "b"], ["1", "2"]]) == "a,b\n1,2\n", "Expected text")
assert(
    csv.text([]) == "" and csv.text([[]]) == "\n" and csv.text([[""]]) == "\n",
    "Expected empty"
)
assert(csv.text([["a,b", "c"]]) == "\"a,b\",c\n", "Expected a quoted separator")
assert(csv.text([["say \"hi\""]]) == "\"say \"\"hi\"\"\"\n", "Expected doubled quotes")
assert(csv.text([["l1\nl2", "a\rb"]]) == "\"l1\nl2\",\"a\rb\"\n", "Expected quoted breaks")
assert(csv.text([["a b", " c "]]) == "a b, c \n", "Expected no quotes for spaces")
assert(csv.text([["a;b", "c,d"]], ";") == "\"a;b\";c,d\n", "Expected another separator")

let sample = [["id", "note"], ["1", "has, comma"], ["2", "a \"q\"\nline"], ["", ""], ["x", "y"]]
assert(csv.parse(csv.text(sample)).join("|") == sample.join("|"), "Expected a round trip")
let tabbed = csv.text(sample, "\t")
assert(csv.parse(tabbed, "\t").join("|") == sample.join("|"), "Expected a tab trip")

fn reason(text: str) -> any { try csv.parse(text) catch e { e.message } }
assert(
    reason("\"abc") == "csv.parse: a quote is never closed at line 1",
    "Expected an open quote"
)
assert(
    reason("a\nb\n\"c\nd") == "csv.parse: a quote is never closed at line 3",
    "Expected the line where the quote opened"
)
assert(reason("a\nb\"c") == "csv.parse: a quote inside a field at line 2", "Expected a bad quote")
assert(
    reason("a\n\"b\nc\"d") == "csv.parse: text after a closing quote at line 3",
    "Expected text after a quote to fail"
)
assert(try csv.parse("\"") catch e { e.data } == "syntax", "Expected the kind of a failure")
