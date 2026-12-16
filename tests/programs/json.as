# the json module reads and writes json text
use json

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
    reason("\{\"a\" 1}") == "json.parse: unexpected byte at byte 5",
    "Expected a missing colon"
)
assert(reason("[1] 2") == "json.parse: unexpected byte at byte 4", "Expected one value")
assert(
    reason("\"open") == "json.parse: the text ends early at byte 5",
    "Expected an open string"
)
assert(reason("tru") == "json.parse: unexpected byte at byte 0", "Expected a bad word to fail")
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

for bad in ["\"\\ud800\"", "\"\\udc00\"", "01", "-01", "1e400", "\"a\tb\""] {
    assert((try json.parse(bad) catch e { e.data }) == "syntax", "Expected {bad} to fail")
}
assert(json.parse("\"\\ud83d\\ude00\"") == "😀", "Expected a surrogate pair to give one character")
let selfish = []
selfish.push(selfish)
assert((try json.text(selfish) catch e { e.data }) == "bad_value", "Expected a cycle to fail")
assert(json.text(-0.0) == "-0", "Expected negative zero as json text")
assert(1 / json.parse("-0") < 0, "Expected json to read negative zero back")

let twice = json.parse("\{\"a\": 1, \"b\": 2, \"a\": 3}")
assert(twice.keys().join() == "ab" and twice["a"] == 3, "Expected the last duplicate to win")
assert(
    reason("1e400") == "json.parse: a number too large at byte 5",
    "Expected a huge number to fail"
)
assert(json.parse("1e-400") == 0, "Expected a tiny number to read as 0")
assert(json.parse("9007199254740993") == 9007199254740992, "Expected the nearest float")
assert(json.text([1e30, 100, 0.5, 1e-7]) == "[1e30,100,0.5,1e-7]", "Expected numbers in short form")
let deep = "[".repeat(128) + "]".repeat(128)
assert(json.text(json.parse(deep)) == deep, "Expected 128 levels to read back")
assert(
    reason("[".repeat(129) + "]".repeat(129)) == "json.parse: nested too deeply at byte 128",
    "Expected 129 levels to fail"
)
assert(
    (try json.text("\xff") catch e { e.data }) == "bad_value",
    "Expected text that is not utf8 to fail"
)
assert(json.text("a\tb\r") == "\"a\\tb\\r\"", "Expected short escapes")
