# regex

`use regex`

A pattern is a string that describes text. A match takes time in proportion to the length of the
text, so no pattern can run for long on a short text. The pattern syntax is the one of the
[regex package](https://github.com/Lex-Dellimere/Regex/blob/main/docs/syntax.md), which is the
syntax of Rust's regex crate. It has no backreferences and no look around.

## Functions

- `regex.is_match(pattern, text)` returns `true` when the pattern matches somewhere in the text.
- `regex.find(pattern, text, from)` returns the first match that starts at or after the byte
  index `from`, or `nil` when there is none. `from` is 0 when left out, and a `from` below 0 is
  0. A `from` past the end of the text gives `nil`.
- `regex.find_all(pattern, text)` returns an array of every match in order. No two overlap.
- `regex.count(pattern, text)` returns the number of matches that `regex.find_all` would give.
- `regex.replace(pattern, text, with)` returns the text with `with` in place of the first match.
- `regex.replace_all(pattern, text, with)` returns the text with `with` in place of every match.
- `regex.replacen(pattern, text, limit, with)` replaces the first `limit` matches, or every
  match when `limit` is 0.
- `regex.split(pattern, text)` returns an array of the pieces of the text between the matches.
- `regex.splitn(pattern, text, limit)` returns at most `limit` pieces, the last one holding the
  rest of the text, or every piece when `limit` is 0.
- `regex.escape(text)` returns the text with a backslash in front of each byte that a pattern
  gives a meaning to, so the result matches the text itself.

A match is a map with four keys.

- `"start"` and `"end"` are byte indexes, and `text.slice(start, end)` is the match.
- `"text"` is the matched text.
- `"groups"` is an array with the text of each group, in the order of their opening brackets.
  A group that took no part in the match gives `nil`.

## Patterns

A backslash in an Assay string is written twice, so the pattern `\d+` is the string `"\\d+"`.
A `{` is written `\{`, so the pattern `\d{3}` is the string `"\\d\{3}"`.

- `.` matches any character but a line break, `\d`, `\w` and `\s` match a digit, a word
  character and a space, and `\D`, `\W` and `\S` match the rest. `\b` holds at the edge of a
  word and `\B` holds where `\b` does not.
- `[abc]`, `[a-z]` and `[^abc]` are classes. A class can hold `\d`, `\w` and `\s`.
- `^` and `$` hold at the start and the end of the text, or of each line after `(?m)`.
- `(x)` is a group, `(?P<name>x)` a group with a name, and `(?:x)` a group that keeps nothing.
- `x|y` matches `x` or `y`. `x*`, `x+`, `x?`, `x{3}`, `x{3,}` and `x{3,5}` repeat `x`, and a `?`
  after any of them makes it take as few as it can. A count is at most 100000.
- `\p{Greek}` and `\p{Lu}` match a script and a category of Unicode.
- `(?i)`, `(?m)`, `(?s)`, `(?x)` and `(?U)` turn on case folding, lines, a dot that matches a
  line break, spaces in the pattern and lazy repeats. `(?i:x)` holds only for `x`, and `(?-i)`
  turns a flag off.

The match that starts first wins. Among the matches with the same start, the left branch of a
`|` comes before the right one, and a repeat takes as many as it can and still let the rest of
the pattern match, as in Perl.

The text is read as UTF-8. `.` matches a whole character, `\w` matches the letters of every
script, `(?i)` folds the case of every script, and a match never starts inside a character.
`(?-u)` at the start of a pattern turns this off, and then `.` matches one byte, `\w` matches
only `[0-9A-Za-z_]` and `\xE9` matches the byte `0xE9`. A byte that is not valid UTF-8 matches
only in that mode.

A match can be empty. After a match, an empty match at the place where it ended is skipped, so
`a*` on `baac` matches at 0, at 1 to 3 and at 4. The empty pattern matches at every character
boundary, including both ends.

In `with`, `$0` is the match, `$1` the first group, `$name` or `${name}` a group with a name and
`$$` a dollar sign. A `$name` takes every letter, digit and `_` that follows, so `${1}x` is group
1 and then an `x`, and `$1x` is the group called `1x`. A group that took no part, or that does
not exist, gives nothing. A `$` that is followed by no name stays.

The module keeps the last 8 patterns compiled, for each task.

## Functions of the package

Each function follows the function of the package with the prefix `regex_`: `regex.is_match`
calls `regex_is_match`, `regex.find_all` calls `regex_find_all`, and so on. `regex.find` takes
the place of `regex_find_at` and of `regex_captures_at`, because a match here carries its
groups. The package has the full rules of the syntax, the replacement text and the empty
matches.

- [regex package](https://github.com/Lex-Dellimere/Regex) holds the source, the syntax and the
  limits.

## Failures

A pattern that cannot be compiled raises a failure with the data `"syntax"`. The message says
what is wrong and at which byte of the pattern, as in `unclosed group at byte 0`. A pattern
that the package refuses for its size, its nesting or an unsupported feature fails the same
way.

```assay
use regex

let kind = try regex.is_match("(a", "a") catch e { e.data }
print(kind)
let text = try regex.is_match("(a", "a") catch e { e.message }
print(text)
print(try regex.find("(?=a)", "a") catch e { e.message })
print(try regex.count("a\{2,1}", "a") catch e { e.message })
print(try regex.is_match("(a\{1000})\{1000}", "") catch e { e.message })
```

```output
syntax
regex.is_match: unclosed group at byte 0
regex.find: look-around is not supported at byte 0
regex.count: repetition range is out of order at byte 1
regex.is_match: compiled pattern is too big at byte 0
```

The first `try` gives the `data` of the failure, which is `syntax`. The second gives the
message, which names the function and then says what is wrong and where. The third pattern uses a
look around, which the package does not support. The fourth has a count that runs from 2 down to
1. The fifth would compile to more than 10 MiB.

These are faults, and no `try` catches them:

- an argument of the wrong type, such as a number where the text goes
- a `from`, `limit` or other count that is no whole number
- a `regex.replace`, `regex.replace_all` or `regex.replacen` that would make a text of more than
  1 GiB

## Cost

Each call costs fuel for the text it reads, one step for each 64 bytes, and a call that has to
compile a pattern costs one step for each state of the compiled pattern. A pattern that is
already compiled costs nothing more. A fuel limit bounds the work of a call this way.

## Finding a match

```assay
use regex

let line = "2026-12-13 ann@example.org paid 40 and then 2"

let date = regex.find("(\\d+)-(\\d+)-(\\d+)", line)
print(date["text"], "at", date["start"], "to", date["end"])
print(date["groups"])
print(regex.is_match("^\\d\{4}-", line))
print(regex.is_match("^paid", line))
print(regex.find("\\bpaid\\b", line)["start"])
print(regex.find("nobody", line))
```

```output
2026-12-13 at 0 to 10
["2026", "12", "13"]
true
false
27
nil
```

- `line` holds a date, an address and two numbers.
- `regex.find` with three groups of digits gives the first match. Its `"text"` is `2026-12-13`,
  which starts at byte 0 and ends at byte 10, so the first output line is
  `2026-12-13 at 0 to 10`.
- `date["groups"]` holds the three groups, which makes the second output line.
- `regex.is_match("^\\d\{4}-", line)` is `true`, because the line starts with four digits and a
  dash, and `regex.is_match("^paid", line)` is `false`, because `^` holds only at the start.
- `\bpaid\b` finds the word at byte 27, which is the fifth output line.
- A pattern with no match gives `nil`, which prints as `nil`.

## Groups and where to start

```assay
use regex

let host = regex.find("(\\w+)@([\\w.]+)(:\\d+)?", "mail ann@example.org now")
print(host["groups"])
print(host["groups"][2])

let again = regex.find("o", "foo boo", 3)
print(again["start"])
print(regex.find("o", "foo", 9))

let names = regex.find("(?P<user>\\w+)@(?P<site>\\w+)", "ann@home")
print(names["groups"])
```

```output
["ann", "example.org", nil]
nil
5
nil
["ann", "home"]
```

- The pattern has three groups, and the third one is optional. The match gives `"ann"` and
  `"example.org"`, and the third group took no part, so it is `nil`. That is the first output
  line, and the second is `host["groups"][2]`, which is `nil` too.
- `regex.find("o", "foo boo", 3)` starts at byte 3, which is the space. The first `o` after it is
  at byte 5, which makes the third output line.
- A start past the end of the text, such as 9 on a text of 3 bytes, gives `nil`.
- A group with a name still sits at its place in `"groups"`, which is the last output line.

## Every match

```assay
use regex

let line = "2026-12-13 ann@example.org paid 40 and then 2"
let numbers = regex.find_all("\\b\\d+\\b", line)
print(len(numbers))
for found in numbers {
    print(found["text"], found["start"])
}
print(regex.count("\\d", line))
print(regex.count("x*", "abc"))
print(regex.find_all("a*", "baac").map(fn (m) { [m["start"], m["end"]] }))
```

```output
5
2026 0
12 5
13 8
40 32
2 44
11
4
[[0, 0], [1, 3], [4, 4]]
```

- `\b\d+\b` matches each run of digits that stands alone as a word. A dash is no word
  character, so the three parts of the date count, and so do 40 and 2. The first output line is
  the count 5.
- Each of the next five lines prints the text and the start of one match.
- `regex.count("\\d", line)` counts single digits and gives 11.
- `x*` matches the empty text, so `regex.count("x*", "abc")` is 4, one at each end and one
  between each two letters.
- `a*` on `baac` matches the empty text at 0, then `aa` from 1 to 3, then the empty text at 4.
  The empty match at 3 is skipped because the match before it ended there.

## Replacing

```assay
use regex

let line = "ann@example.org and bob@work.net"
print(regex.replace_all("(\\w+)@([\\w.]+)", line, "$1 at $2"))
print(regex.replace("(\\w+)@([\\w.]+)", line, "$1 at $2"))
print(regex.replacen("\\w+@", line, 1, "<>"))
print(regex.replace_all("(?P<user>\\w+)@", line, "$\{user}~"))
print(regex.replace_all("o", "foo", "$$0"))
print(regex.replace_all("\\d+", "room 12, floor 3", "[$0]"))
print(regex.replace_all("(a)", "a", "$1x|$\{1}x"))
```

```output
ann at example.org and bob at work.net
ann at example.org and bob@work.net
<>example.org and bob@work.net
ann~example.org and bob~work.net
f$0$0
room [12], floor [3]
|ax
```

- The first line replaces both addresses with the groups in a new order.
- `regex.replace` changes only the first one, which is the second line.
- `regex.replacen` with a limit of 1 changes the first match too, so the third line has the
  user part and `@` of only the first address replaced with `<>`.
- `$\{user}` reads the group with that name.
- `$$0` is a dollar sign and then `0`, so each `o` in `foo` becomes `$0`.
- `[$0]` puts the match in brackets.
- `$1x` reads a group called `1x`, which does not exist and gives nothing. `$\{1}x` reads group 1
  and then adds an `x`. The last line is `|ax`.

## Splitting

```assay
use regex

print(regex.split("\\s*,\\s*", "tea , milk,sugar"))
print(regex.split(",", "a,,b,"))
print(regex.splitn(",", "a,b,c,d", 2))
print(regex.split("", "abc"))
print(regex.split("\\d", "abc"))
```

```output
["tea", "milk", "sugar"]
["a", "", "b", ""]
["a", "b,c,d"]
["", "a", "b", "c", ""]
["abc"]
```

- Each match is cut out of the text, and the pieces on both sides stay. A match at the end
  leaves an empty last piece, so `"a,,b,"` gives four pieces.
- `regex.splitn` with a limit of 2 cuts once and keeps the rest in the second piece.
- The empty pattern cuts at every boundary, so `"abc"` gives an empty piece at each end and one
  piece for each letter.
- A pattern with no match gives the whole text as the only piece.

## Unicode and bytes

```assay
use regex

let text = "café au lait"
print(regex.find("\\w+", text)["text"])
print(regex.find("\\w+", text)["end"])
print(len(regex.find_all(".", "é")))
print(regex.is_match("(?i)CAFÉ", text))
print(regex.find("(?-u)\\w+", text)["text"])
print(regex.find("\\p\{Greek}+", "ab αβγ")["text"])
print(regex.escape("1+1=[2]?"))
print(regex.is_match(regex.escape("1+1=[2]?"), "so 1+1=[2]? yes"))
```

```output
café
5
1
true
caf
αβγ
1\+1=\[2\]\?
true
```

- `\w+` reads the whole word `café`, and the match ends at byte 5, because `é` takes two bytes.
- `.` matches the one character `é`, so `find_all` gives one match.
- `(?i)CAFÉ` matches `café`, because the case folding covers every script.
- `(?-u)\w+` matches bytes, so the word stops before `é` and the result is `caf`.
- `\p\{Greek}+` matches the Greek letters.
- `regex.escape` puts a backslash before `+`, `[`, `]` and `?`, and the escaped pattern matches
  the same characters in a longer text.

## Many groups on a long text

```assay
use regex

let pattern = "^" + "(a*)".repeat(20) + "$"
let found = regex.find(pattern, "a".repeat(100000))
print(len(found["groups"]), found["end"])
print(found["groups"][0] == "a".repeat(100000), found["groups"][19] == "")

let pairs = regex.find_all("(a)(b)".repeat(10), "ab".repeat(50000))
print(len(pairs), pairs[0]["end"])
```

```output
20 100000
true true
5000 20
```

- The pattern has 20 groups and the text is 100000 bytes long. The match covers all of it, so the
  first output line is `20 100000`.
- The first group takes every `a`, because a repeat takes as many as it can. The last group
  is empty. That is the second line.
- `(a)(b)` ten times is a pattern of 20 groups that matches 20 bytes. On `ab` repeated 50000
  times it finds 5000 matches, and the first one ends at byte 20, which is the last line.
