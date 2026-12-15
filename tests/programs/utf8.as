# the utf8 module counts and cuts text by code points

let utf8 = import "utf8"

let mixed = "h\xC3\xA9llo \xE2\x82\xAC \xF0\x9F\x98\x80"
let euro = "\xE2\x82\xAC", face = "\xF0\x9F\x98\x80", e_acute = "\xC3\xA9"

assert(utf8.valid("") and utf8.valid("plain") and utf8.valid(mixed), "Expected valid text")
assert(
    not utf8.valid("\xFF") and not utf8.valid("a\x80") and not utf8.valid("\xC3"),
    "Expected bad bytes"
)
assert(
    not utf8.valid("\xC0\x80") and not utf8.valid("\xED\xA0\x80"),
    "Expected overlong and surrogate"
)
assert(
    not utf8.valid("\xF4\x90\x80\x80") and not utf8.valid("\xE2\x82"),
    "Expected a range and a cut"
)
assert(utf8.valid("\xF4\x8F\xBF\xBF") and utf8.valid("\xEF\xBF\xBD"), "Expected the last points")

assert(utf8.count("") == 0 and utf8.count("abc") == 3, "Expected ASCII counts")
assert(utf8.count(mixed) == 9 and len(mixed) == 15, "Expected 9 points in 15 bytes")
assert(
    utf8.count(euro) == 1 and utf8.count(face) == 1 and utf8.count(e_acute) == 1,
    "Expected one"
)

assert(utf8.points("").join() == "" and utf8.points("Az").join(",") == "65,122", "Expected ASCII")
assert(utf8.points(mixed).join(",") == "104,233,108,108,111,32,8364,32,128512", "Expected points")
assert(utf8.points("\xF4\x8F\xBF\xBF")[0] == 1114111, "Expected the last point")
assert(utf8.text([]) == "" and utf8.text([72, 105]) == "Hi", "Expected ASCII text")
assert(utf8.text([233, 8364, 128512]) == e_acute + euro + face, "Expected text from points")
let edges = utf8.text([0, 127, 128, 2047, 2048, 65535, 65536, 1114111])
let coded = "0,127,194,128,223,191,224,160,128,239,191,191,240,144,128,128,244,143,191,191"
assert(edges.bytes().join(",") == coded, "Expected the edges of each length")
check all s: str -> not utf8.valid(s) or utf8.text(utf8.points(s)) == s

assert(utf8.slice(mixed, 0, 3) == "h" + e_acute + "l", "Expected the first three points")
assert(utf8.slice(mixed, 6, 7) == euro and utf8.slice(mixed, 8) == face, "Expected one point")
assert(utf8.slice(mixed) == mixed and utf8.slice(mixed, 0) == mixed, "Expected the whole text")
assert(
    utf8.slice(mixed, -1) == face and utf8.slice(mixed, -3, -2) == euro,
    "Expected from the end"
)
assert(utf8.slice(mixed, 7, 3) == "" and utf8.slice(mixed, 20) == "", "Expected an empty slice")
assert(utf8.slice(mixed, -50, 2) == "h" + e_acute, "Expected a low clamp")
assert(utf8.slice(mixed, 8, 50) == face, "Expected a high clamp")
assert(utf8.slice("", 0, 1) == "" and utf8.slice("abc", 1, 2) == "b", "Expected ASCII slices")
assert(utf8.slice(mixed, nil, 2) == "h" + e_acute, "Expected nil to leave out a bound")

fn kind(f: fn, s: any) -> any { try f(s) catch e { e.data } }
assert(kind(utf8.count, "\xFF") == "encoding", "Expected count to fail")
assert(kind(utf8.points, "a\xC3") == "encoding", "Expected points to fail")
assert(try utf8.slice("\x80", 0, 1) catch e { e.data } == "encoding", "Expected slice to fail")
let why = try utf8.count("\xC0") catch e { e.message }
assert(why == "utf8.count: the text is not UTF-8", "Expected the words of a failure")
assert(utf8.valid("\xFF") == false, "Expected valid to answer false")
