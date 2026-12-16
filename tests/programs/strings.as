# strings join with +, order by bytes and measure with len, and str, num and type work on them

let name = "lepton"
assert(name + "!" == "lepton!", "Expected + to join two strings")
assert("" + "" == "", "Expected two empty strings to join to the empty string")
assert("x" + "" == "x", "Expected joining with the empty string to keep the text")

let line = "{name} has {len(name)} bytes"
assert(line == "lepton has 6 bytes", "Expected a string to hold the text of each value")
assert(len(line) == 18, "Expected len to count bytes")

assert("ab" < "b", "Expected a smaller first byte to order first")
assert("abc" < "abd", "Expected the first differing byte to decide")
assert("ab" < "abc", "Expected a prefix to order first")
assert("b" > "ab", "Expected greater than")
assert("a" <= "a" and "a" >= "a", "Expected equal strings to be in both orders")
assert("b" < "a" == false, "Expected b not to be less than a")

assert(name[0] == 'l' and name[5] == 'n', "Expected s[i] to give a byte")
assert(len("say \"hi\"") == 8, "Expected \\\" to be one quote byte")
assert("say \"hi\"" == "say \x22hi\x22", "Expected both quote spellings to agree")

let same = "a" + "b"
assert(same == "ab", "Expected a joined string to equal a literal")
assert("ab" == same, "Expected a literal to equal a joined string")
assert(same != "ac", "Expected different text to differ")

assert(str(12) == "12", "Expected str of a whole number")
assert(str(1.5) == "1.5", "Expected str of a fraction")
assert(str(nil) == "nil", "Expected str of nil")
assert(str(true) == "true", "Expected str of a boolean")
assert(str("text") == "text", "Expected str of a string")

assert(num("42") == 42, "Expected num of an integer")
assert(num("-1.5e2") == -150, "Expected num of a signed exponent number")
assert(num("0xFF") == 255, "Expected num of hex")
assert(num("0b101") == 5, "Expected num of binary")
assert(num("  7 ") == 7, "Expected num to ignore white space around the text")
assert(num("abc") == nil, "Expected nil for text that is not a number")
assert(num("") == nil, "Expected nil for empty text")
assert(num("1.") == nil, "Expected nil for a trailing point")
assert(num("12x") == nil, "Expected nil for trailing letters")

assert(type(1) == "number", "Expected number")
assert(type("a") == "string", "Expected string")
assert(type(true) == "boolean", "Expected boolean")
assert(type(nil) == "nil", "Expected nil")
assert(type(fn () { 1 }) == "function", "Expected function")
assert(type(print) == "function", "Expected a built in to be a function")

var i = 0
var built = ""
for i < 100 { built = built + "ab"; i += 1 }
assert(len(built) == 200, "Expected repeated joins to grow the string")

assert("abcde".slice(2147483648) == "", "Expected a start past the end to give nothing")
assert("abcde".slice(5000000000, 2) == "", "Expected a huge start to stay past the end")
