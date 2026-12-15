# the json module reads and writes json text

let json = import "json"

let v = json.parse(
    " \{\"name\": \"assay\", \"tags\": [1, 2.5, -3e2, true, false, null], \"in\": \{}} "
)
assert(type(v) == "map" and v["name"] == "assay", "Expected an object as a map")
assert(v["tags"].join(",") == "1,2.5,-300,true,false,nil", "Expected the values of an array")
assert(len(v["in"]) == 0 and v.keys().join(",") == "name,tags,in", "Expected keys in file order")
assert(json.parse("\"a\\n\\t\\\"\\\\\\/b\"") == "a\n\t\"\\/b", "Expected the escapes")
assert(json.parse("\"\\u0041\\u00e9\"") == "A\xC3\xA9", "Expected \\u escapes as utf8")
assert(json.parse("\"\\ud83d\\ude00\"") == "\xF0\x9F\x98\x80", "Expected a pair of \\u escapes")
assert(
    json.parse("12") == 12 and json.parse("-0.5") == -0.5 and json.parse("1E2") == 100,
    "Expected numbers"
)
assert(
    json.parse("null") == nil and json.parse("[]").join() == "",
    "Expected null and an empty array"
)

assert(
    json.text(v) == "\{\"name\":\"assay\",\"tags\":[1,2.5,-300,true,false,null],\"in\":\{}}",
    "Expected text"
)
assert(json.text("q\"\\\n\x01") == "\"q\\\"\\\\\\n\\u0001\"", "Expected a string with escapes")
assert(
    json.text([1, ["a": nil]], 2) == "[\n  1,\n  \{\n    \"a\": null\n  }\n]",
    "Expected indents"
)
assert(
    json.text([]) == "[]" and json.text([:], 2) == "\{}",
    "Expected empty values to stay short"
)
let again = json.parse(json.text(v, 4))
assert(json.text(again) == json.text(v), "Expected text to read back the same")

fn reason(text: str) -> any { try json.parse(text) catch e { e.message } }
assert(reason("") == "json.parse: the text ends early at byte 0", "Expected empty text to fail")
assert(
    reason("[1,") == "json.parse: the text ends early at byte 3",
    "Expected an open array to fail"
)
assert(
    reason("\{\"a\" 1}") == "json.parse: expected ':' after a key at byte 5",
    "Expected a missing colon"
)
assert(reason("[1] 2") == "json.parse: text after the value at byte 4", "Expected one value")
assert(
    reason("\"open") == "json.parse: a string does not end at byte 5",
    "Expected an open string"
)
assert(reason("tru") == "json.parse: unknown word at byte 0", "Expected a bad word to fail")
assert(
    reason("[".repeat(100000)).starts("json.parse: nested too deeply"),
    "Expected deep text to fail"
)
assert(
    try json.parse("\{") catch e { e.data } == "syntax",
    "Expected the kind of a parse failure"
)
assert(
    try json.text([1: 2]) catch e { e.message } == "json.text: a key must be a string",
    "Expected string keys"
)
assert(
    try json.text([0 / 0]) catch e { e.message } == "json.text: cannot write nan",
    "Expected nan to fail"
)
assert(
    try json.text(fn () { 1 }) catch e { e.message } == "json.text: cannot write function",
    "Expected a kind check"
)
