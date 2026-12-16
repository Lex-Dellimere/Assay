# the utf8 module counts and cuts text by code points
use utf8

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
assert(kind(utf8.points, "a\xC3") == "encoding", "Expected points to fail")
assert(try utf8.slice("\x80", 0, 1) catch e { e.data } == "encoding", "Expected slice to fail")
let why = try utf8.points("\xC0") catch e { e.message }
assert(why == "utf8.points: the text is not UTF-8", "Expected the words of a failure")
assert(utf8.valid("\xFF") == false, "Expected valid to answer false")

assert(utf8.count("\xFF") == 1 and utf8.count("\xFF\xFFa\xC3") == 4, "Expected a bad byte to count")
assert(utf8.count("\xE2\x82") == 2 and utf8.count("\xC0\x80") == 2, "Expected a cut to count")

let sample = "n\xC3\xAF\xE2\x82\xAC\xF0\x9F\x98\x80"
assert(utf8.span(sample, 0) == 1 and utf8.span(sample, 1) == 2, "Expected spans of 1 and 2")
assert(utf8.span(sample, 3) == 3 and utf8.span(sample, 6) == 4, "Expected spans of 3 and 4")
assert(utf8.span(sample, 2) == 1 and utf8.span(sample, 7) == 1, "Expected 1 inside a point")
assert(utf8.span(sample, 10) == 1 and utf8.span(sample, -1) == 1, "Expected 1 out of range")
assert(utf8.span("\xFF", 0) == 1 and utf8.span("\xE2\x82", 0) == 1, "Expected 1 for bad bytes")
assert(
    utf8.span("\xC0\x80", 0) == 1 and utf8.span("\xED\xA0\x80", 0) == 1,
    "Expected 1 for bad forms"
)

assert(utf8.at(sample, 0) == 110 and utf8.at(sample, 1) == 239, "Expected n and the diaeresis")
assert(utf8.at(sample, 3) == 8364 and utf8.at(sample, 6) == 128512, "Expected euro and face")
assert(utf8.at(sample, 2) == 65533 and utf8.at(sample, 10) == 65533, "Expected U+FFFD")
assert(utf8.at(sample, -1) == 65533 and utf8.at("\xFF", 0) == 65533, "Expected U+FFFD for bad")
assert(utf8.at("\xF4\x8F\xBF\xBF", 0) == 1114111, "Expected the last point")
assert(utf8.at("\xF4\x90\x80\x80", 0) == 65533, "Expected U+FFFD above the range")

assert(utf8.offset(sample, 0) == 0 and utf8.offset(sample, 1) == 1, "Expected the first offsets")
assert(utf8.offset(sample, 2) == 3 and utf8.offset(sample, 3) == 6, "Expected the later offsets")
assert(utf8.offset(sample, 4) == 10 and utf8.offset(sample, 99) == 10, "Expected the end")
assert(utf8.offset(sample, -3) == 0 and utf8.offset("", 5) == 0, "Expected 0")

assert(utf8.len(0) == 1 and utf8.len(127) == 1 and utf8.len(128) == 2, "Expected 1 and 2 bytes")
assert(utf8.len(2047) == 2 and utf8.len(2048) == 3 and utf8.len(65535) == 3, "Expected 2 and 3")
assert(utf8.len(65536) == 4 and utf8.len(1114111) == 4, "Expected 4 bytes")
assert(utf8.len(55296) == 3 and utf8.len(57343) == 3, "Expected 3 for a surrogate")
assert(utf8.len(1114112) == 3 and utf8.len(-1) == 3 and utf8.len(5000000000) == 3, "Expected 3")

assert(utf8.encode(65).join(",") == "65", "Expected one byte")
assert(utf8.encode(233).join(",") == "195,169", "Expected two bytes")
assert(utf8.encode(8364).join(",") == "226,130,172", "Expected the euro")
assert(utf8.encode(128512).join(",") == "240,159,152,128", "Expected the face")
assert(utf8.encode(0).join(",") == "0", "Expected a zero byte")
assert(utf8.encode(55296).join(",") == "239,191,189", "Expected U+FFFD for a surrogate")
assert(utf8.encode(1114112).join(",") == "239,191,189", "Expected U+FFFD above the range")
assert(utf8.encode(-1).join(",") == "239,191,189", "Expected U+FFFD below 0")

assert(utf8.string(65) == "A" and utf8.string(233) == e_acute, "Expected A and e acute")
assert(utf8.string(8364) == euro and utf8.string(128512) == face, "Expected euro and face")
let fffd = "\xEF\xBF\xBD"
assert(utf8.string(57343) == fffd and utf8.string(1114112) == fffd, "Expected U+FFFD")
assert(utf8.string(-7) == fffd and utf8.string(4294967296) == fffd, "Expected U+FFFD")
check all n: int -> utf8.encode(n).join(",") == utf8.string(n).bytes().join(",")
check all n: int -> len(utf8.encode(n)) == utf8.len(n)
