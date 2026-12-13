`strings join with +, order by bytes and measure with #, and fmt, str, num and type work on them`

def name = "lepton";
assert(name + "!" == "lepton!", "Expected + to join two strings");
assert("" + "" == "", "Expected two empty strings to join to the empty string");
assert("x" + "" == "x", "Expected joining with the empty string to keep the text");

def line = fmt("? has ? bytes", name, #name);
assert(line == "lepton has 6 bytes", "Expected fmt to fill each ?");
assert(#line == 18, "Expected # to count bytes");
assert(fmt("no marks") == "no marks", "Expected fmt to copy a plain format");
assert(fmt("? ?", 1) == "1 ", "Expected a ? without an argument to print nothing");

assert("ab" < "b", "Expected a smaller first byte to order first");
assert("abc" < "abd", "Expected the first differing byte to decide");
assert("ab" < "abc", "Expected a prefix to order first");
assert("b" > "ab", "Expected greater than");
assert("a" <= "a" && "a" >= "a", "Expected equal strings to be in both orders");
assert(("b" < "a") == false, "Expected b not to be less than a");

assert(name[0] == 'l' && name[5] == 'n', "Expected s[i] to give a byte");
assert(#"say \"hi\"" == 8, "Expected \\\" to be one quote byte");
assert("say \"hi\"" == "say \x22hi\x22", "Expected both quote spellings to agree");

def same = "a" + "b";
assert(same == "ab", "Expected a joined string to equal a literal");
assert("ab" == same, "Expected a literal to equal a joined string");
assert(same != "ac", "Expected different text to differ");

assert(str(12) == "12", "Expected str of a whole number");
assert(str(1.5) == "1.5", "Expected str of a fraction");
assert(str(nil) == "nil", "Expected str of nil");
assert(str(true) == "true", "Expected str of a boolean");
assert(str("text") == "text", "Expected str of a string");

assert(num("42") == 42, "Expected num of an integer");
assert(num("-1.5e2") == -150, "Expected num of a signed exponent number");
assert(num("0xFF") == 255, "Expected num of hex");
assert(num("0b101") == 5, "Expected num of binary");
assert(num("  7 ") == 7, "Expected num to ignore white space around the text");
assert(?num("abc"), "Expected nil for text that is not a number");
assert(?num(""), "Expected nil for empty text");
assert(?num("1."), "Expected nil for a trailing point");
assert(?num("12x"), "Expected nil for trailing letters");

assert(type(1) == "number", "Expected number");
assert(type("a") == "string", "Expected string");
assert(type(true) == "boolean", "Expected boolean");
assert(type(nil) == "nil", "Expected nil");
assert(type(fun () -> 1) == "function", "Expected function");
assert(type(printf) == "function", "Expected a built in to be a function");

var i = 0;
var built = "";
loop (nil; i < 100; i += 1) { built = built + "ab"; }
assert(#built == 200, "Expected repeated joins to grow the string");
