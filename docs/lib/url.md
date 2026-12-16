# url

`use url`

- `url.parse(text)` returns a map with the parts of an absolute URL.
- `url.query(text)` returns the map of names to values of a query such as `"a=1&b=2"`.
- `url.text(parts)` returns the URL that a map of parts stands for. It reads the keys that
  `url.parse` gives and leaves out each part that is `nil` or missing.
- `url.escape(text)` returns the text with each byte but the letters, the digits and `-._~`
  written as `%` and two hex digits.
- `url.unescape(text)` returns the text with each `%` and two hex digits replaced by the byte.
  A `+` stays a `+`.

A URL reads as `scheme://user@host:port/path?query#fragment`. The scheme is `http`, `https`,
`ws` or `wss` in any case, and `//` follows it. A space, a control byte or a byte above 126
makes the text a bad URL, and so does a port of 0 or above 65535. The map of `url.parse` has
these keys in this order:

- `"scheme"` is the scheme as it was written, so `"HTTP"` stays `"HTTP"`.
- `"user"` holds all the text before the `@`, a password included, and is `nil` when the URL
  has none.
- `"host"` is a string. A host in square brackets, such as `[::1]`, loses its brackets.
- `"port"` is a number. It is 80 for `http` and `ws` and 443 for `https` and `wss` when the URL
  gives none.
- `"path"` is a string that keeps its escapes. It is `"/"` when the URL has none.
- `"query"` is a map of names to values in the order of the URL. Names and values are unescaped,
  and a `+` stands for a space. A name without a `=` has the value `""`, and a name that
  repeats keeps its last value. `url.text` escapes each name and value, and writes a space as
  `%20`.
- `"fragment"` is a string, or `nil` when the URL has none.

`url.text` puts brackets around a host that holds a `:`. A relative reference such as
`/a/b?x=1`, and a URL such as `mailto:a@b.c` or `file:///etc/hosts`, is not a URL that
`url.parse` reads. `url.query` reads the query of such a reference.

The module binds the URL and query functions of
[std http](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/http.mettle).
`url.parse` is `http_url_parse`, `url.query` is `http_query_next` with `http_percent_decode`,
`url.escape` is `http_percent_encode` and `url.unescape` is `http_percent_decode`. `url.text`
has no Mettle function and is part of Assay.

## Failures

A text that Mettle refuses raises a failure. Its `data` is the error text of Mettle, and its
message adds the function name in front. `url.parse` has the data `"bad URL"`, and a `%` that
two hex digits do not follow in `url.parse`, `url.query` and `url.unescape` has the data
`"bad percent escape"`.

An argument of the wrong kind is a fault, such as a text where a map goes, or a `url.text` part
of the wrong kind.

## Reading and writing a URL

```assay
use url

let parts = url.parse("http://ann@example.com:8080/search?q=a%20b&page=2#top")
print(parts["host"], parts["port"], parts["path"])
print(parts["query"], parts["fragment"])
parts["query"]["page"] = "3"
print(url.text(parts))
```

```output
example.com 8080 /search
["q": "a b", "page": "2"] top
http://ann@example.com:8080/search?q=a%20b&page=3#top
```

- `url.parse` cuts the text into parts. The first `print` makes line 1 from the host, the port
  and the path.
- The second `print` makes line 2. `parts["query"]` is a map with the names in the order of the
  URL, and `%20` in the value of `q` became a space.
- `parts["query"]["page"] = "3"` changes one value in the map.
- `url.text(parts)` makes line 3. It writes the URL again with the new page, and it escapes the
  space in `"a b"` as `%20`.

## Escapes and queries

```assay
use url

print(url.escape("tea & milk"))
print(url.unescape("tea%20%26%20milk"))
print(url.query("name=Ann+Lee&tag=%C3%A9&tag=b&flag"))
print(url.parse("HTTPS://Example.com")["port"])
```

```output
tea%20%26%20milk
tea & milk
["name": "Ann Lee", "tag": "b", "flag": ""]
443
```

- `url.escape` writes each space and each `&` as a `%` and two hex digits, which is line 1.
- `url.unescape` turns them back, which is line 2.
- `url.query` reads a query that is not part of a URL. `+` became a space in `"Ann Lee"`, the
  second `tag` replaced the first, and `flag` has no `=` so its value is `""`. This is line 3.
- `url.parse("HTTPS://Example.com")` accepts the capital letters. The port is 443 because the
  scheme is `https`, which is line 4.

## Failures

```assay
use url

let why = try url.parse("example.com/index.html") catch e { e.data }
print(why)
let text = try url.unescape("100%") catch e { e.message }
print(text)
print(try url.parse("http://host:80x/") catch e { e.message })
```

```output
bad URL
url.unescape: bad percent escape
url.parse: bad URL
```

- The text `example.com/index.html` has no scheme, so the failure of `url.parse` has the data
  `bad URL`, which is line 1.
- The `%` at the end of `"100%"` has no two hex digits after it. The `try` returns the message,
  which is the function name and the error text, and that is line 2.
- A port of `80x` is not a number, so `url.parse` fails with the message on line 3.
