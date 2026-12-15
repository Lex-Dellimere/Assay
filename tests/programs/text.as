# strings search, cut, change case and split through their methods

let s = "hello world"
assert(s.slice(0, 5) == "hello", "Expected a slice by bytes")
assert(s.slice(6) == "world", "Expected a slice to the end")
assert(s.slice(-5) == "world", "Expected a negative start to count from the end")
assert(s.slice(3, 1) == "", "Expected an empty slice")
assert(s.find("o") == 4, "Expected the first index of the text")
assert(s.find("o", 5) == 7, "Expected find to start at the given index")
assert(s.find("xyz") == nil, "Expected nil when the text is not there")
assert(s.find("") == 0, "Expected the empty text at index 0")
assert(s.has("lo w") and not s.has("low"), "Expected has to test for a part")
assert(s.starts("hello") and not s.starts("world"), "Expected starts")
assert(s.ends("world") and not s.ends("hello"), "Expected ends")
assert("abc".starts("") and "abc".ends(""), "Expected every string to start and end with nothing")

assert(
    str("a,b,,c".split(",")) == "[\"a\", \"b\", \"\", \"c\"]",
    "Expected split to keep empty parts"
)
assert(len("abc".split(",")) == 1, "Expected one part without the separator")
assert(str("  two  words\n".split()) == "[\"two\", \"words\"]", "Expected split on white space")
assert(str("abc".split("")) == "[\"a\", \"b\", \"c\"]", "Expected split into bytes")
assert("a--b--c".split("--").join("+") == "a+b+c", "Expected a separator of two bytes")
assert(len("".split()) == 0 and len("".split(",")) == 1, "Expected the parts of the empty string")

assert("  pad \t\n".trim() == "pad", "Expected trim to drop white space at both ends")
assert("   ".trim() == "", "Expected trim of blanks to be empty")
assert("MiXed 1".upper() == "MIXED 1" and "MiXed 1".lower() == "mixed 1", "Expected case changes")
assert("ab".repeat(3) == "ababab" and "ab".repeat(0) == "", "Expected repeat")
assert("a-b-c".replace("-", "+") == "a+b+c", "Expected replace of every match")
assert("aaa".replace("aa", "b") == "ba", "Expected matches not to overlap")
assert("abc".replace("x", "y") == "abc", "Expected no change without a match")

let string = import "string"
assert(str("AZ".bytes()) == "[65, 90]", "Expected the bytes of a string")
assert(string.from_bytes([104, 105]) == "hi", "Expected a string from bytes")
assert(string.from_bytes("round trip".bytes()) == "round trip", "Expected bytes to round trip")
assert(len(string.from_bytes([0, 255])) == 2, "Expected every byte value to be kept")

var total = 0
for b in "abc" { total += b }
assert(total == 294, "Expected a for loop to give each byte")
for i, b in "xyz" { total += i * b }
assert(total == 294 + 121 + 244, "Expected the index with each byte")

assert(type("") == "string" and len("") == 0, "Expected the empty string to be a string")
assert("ab" + "c" == "abc" and len("ab" + "c") == 3, "Expected a joined string")
assert(str(12.5) + "%" == "12.5%", "Expected str to make text of a number")
