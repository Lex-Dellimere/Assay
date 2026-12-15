`\(expr) inside a string puts the text of a value there`

def n = 3;
def items = ["pen", "ink"];
assert("total \(n * 2) items" == "total 6 items", "Expected the value of an expression");
assert("\(n)" == "3" && "\(n)\(n + 1)" == "34", "Expected values with no text around them");
assert("\(nil) \(true) \(1.5) \(-0.25)" == "nil true 1.5 -0.25", "Expected the text str gives");
assert("\(items)" == str(items) && "\(["a": 1])" == str(["a": 1]), "Expected quoted items");
assert("\("")" == "" && "x\("")y" == "xy", "Expected an empty value to add nothing");

def plain = "kept";
assert("\(plain)" == plain, "Expected a string value as it is");
assert("<\(plain)>" == "<kept>", "Expected a string value without quotes");
assert("\(fun () -> 1)" == "function", "Expected the text of a function");

assert("a \("b \("c \(n)")")" == "a b c 3", "Expected strings to nest");
assert("\((1 + 2) * (3 + 4))" == "21", "Expected parentheses in the expression");
assert("\(items[#items - 1]) \(["k": [7]]["k"][0])" == "ink 7", "Expected brackets");
assert("\(fmt("?-?", 1, 2))" == "1-2", "Expected a call with strings as arguments");
assert("\(")") \(')') \(n `a ) in a comment`)" == ") 41 3", "Expected ) in a string to be text");
assert("\(cond { n > 2: "big", else: "small" })" == "big", "Expected a cond");
assert("\({
    def twice = n * 2;
    twice + 1;
})" == "7", "Expected a block over several lines");

assert("tab\t\(n)\x41\"\(n)\"\n" == "tab\t3A\"3\"\n", "Expected escapes beside a value");
assert("\\(n)" == "\x5c(n)" && #"\\(n)" == 4, "Expected \\\\( to be a backslash and text");
assert(#"ab\(n)cd" == 5 && "\(n)!".repeat(2) == "3!3!", "Expected operators and methods");
assert("\(n)" + "\(n)" == "33" && "\(n)" < "\(n + 1)", "Expected two of them in one expression");

var calls = [];
def note = fun (tag) -> { calls.push(tag); ret tag; };
assert("\(note("a")) \(note("b")) \(note("c"))" == "a b c", "Expected each value in its place");
assert(calls.join("") == "abc", "Expected the parts to run from left to right, once each");

def label = fun (who: str, score: int): str -> "\(who) has \(score)";
check label("ann", 2) == "ann has 2";
check fun (who: str) -> #"[\(who)]" == #who + 2;
assert(label("bob", 10) == "bob has 10", "Expected a value inside a function");

def held = [];
for (i in 0..2000) { held.push("item \(i) of \(2000)"); }
assert(held[1999] == "item 1999 of 2000" && #held[7] == 14, "Expected many strings to survive");
def wide = "\(held)";
assert(#wide > 30000 && wide.starts("[\"item 0 of 2000\", "), "Expected a text longer than 24");
