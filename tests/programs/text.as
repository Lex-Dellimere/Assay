# strings search, cut, change case and split through their methods
use string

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

assert("\x0b\x0c hi \x0b\x0c".trim() == "hi", "Expected trim to drop VT and FF")
assert(
    str("a\x0bb\x0cc d".split()) == "[\"a\", \"b\", \"c\", \"d\"]",
    "Expected split to cut at a vertical tab and a form feed"
)
assert("\x0b\x0c".trim() == "" and len("\x0b\x0c".split()) == 0, "Expected VT and FF to vanish")
assert("\xc2\xa0".trim() == "\xc2\xa0", "Expected a no break space to stay")
assert(
    "\xc3\xa9a".upper() == "\xc3\xa9A" and "\xc3\x89A".lower() == "\xc3\x89a",
    "Expected case changes of ASCII letters only"
)

assert("".repeat(2147483647) == "" and "".repeat(1000000000000) == "", "Expected an empty repeat")
assert("ab".repeat(1000) == "ab".repeat(500) + "ab".repeat(500), "Expected a long repeat to join")
assert("abc".repeat(1) == "abc" and "x".repeat(5) == "xxxxx", "Expected short repeats")

assert("aaab".find("aab") == 1 and "aaaaab".find("aab", 2) == 3, "Expected overlapping starts")
assert("abababab".find("ababc") == nil, "Expected a near match to fail")
assert("abcabcabd".find("abcabd") == 3, "Expected a match after a long partial match")
assert("ababcababab".find("abab", 1) == 5, "Expected find to restart after the given index")
assert("aaaa".find("aa", 3) == nil and "aaaa".find("aa", 2) == 2, "Expected the end of the string")
assert("xaabaabx".split("aab").join("|") == "x||x", "Expected split with a self overlapping part")
assert("aabaab".replace("aab", "x") == "xx", "Expected replace with a self overlapping part")
assert("abaabaaab".replace("aab", "<>") == "ab<>a<>", "Expected each match to change")
assert("aaaaaaaaab".has("aaab") and not "aaaaaaaaaa".has("aaab"), "Expected has to match")
