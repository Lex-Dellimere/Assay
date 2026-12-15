# {expr} inside a string puts the text of a value there

let n = 3
let items = ["pen", "ink"]
assert("total {n * 2} items" == "total 6 items", "Expected the value of an expression")
assert("{n}" == "3" and "{n}{n + 1}" == "34", "Expected values with no text around them")
assert("{nil} {true} {1.5} {-0.25}" == "nil true 1.5 -0.25", "Expected the text str gives")
assert("{items}" == str(items) and "{["a": 1]}" == str(["a": 1]), "Expected quoted items")
assert("{""}" == "" and "x{""}y" == "xy", "Expected an empty value to add nothing")

let plain = "kept"
assert("{plain}" == plain, "Expected a string value as it is")
assert("<{plain}>" == "<kept>", "Expected a string value without quotes")
assert("{fn () { 1 }}" == "function", "Expected the text of a function")

assert("a {"b {"c {n}"}"}" == "a b c 3", "Expected strings to nest")
assert("{(1 + 2) * (3 + 4)}" == "21", "Expected parentheses in the expression")
assert("{items[len(items) - 1]} {["k": [7]]["k"][0]}" == "ink 7", "Expected brackets")
assert("{"{1}-{2}"}" == "1-2", "Expected a call with strings as arguments")
assert("{")"} {')'} {n}" == ") 41 3", "Expected ) in a string to be text")
assert("{when { n > 2 -> "big", else -> "small" }}" == "big", "Expected a when")
assert("{{ let twice = n * 2; twice + 1 }}" == "7", "Expected a block")

assert("tab\t{n}\x41\"{n}\"\n" == "tab\t3A\"3\"\n", "Expected escapes beside a value")
assert("\{n}" == "\x7bn}" and len("\{n}") == 3, "Expected \\\{ to be a brace and text")
assert(len("ab{n}cd") == 5 and "{n}!".repeat(2) == "3!3!", "Expected operators and methods")
assert("{n}" + "{n}" == "33" and "{n}" < "{n + 1}", "Expected two of them in one expression")

var calls = []
fn note(tag: any) -> any { calls.push(tag); return tag }
assert("{note("a")} {note("b")} {note("c")}" == "a b c", "Expected each value in its place")
assert(calls.join("") == "abc", "Expected the parts to run from left to right, once each")

fn label(who: str, score: int) -> str { "{who} has {score}" }
check label("ann", 2) == "ann has 2"
check all who: str -> len("[{who}]") == len(who) + 2
assert(label("bob", 10) == "bob has 10", "Expected a value inside a function")

let held = []
for i in 0..2000 { held.push("item {i} of {2000}") }
assert(
    held[1999] == "item 1999 of 2000" and len(held[7]) == 14,
    "Expected many strings to survive"
)
let wide = "{held}"
assert(
    len(wide) > 30000 and wide.starts("[\"item 0 of 2000\", "),
    "Expected a text longer than 24"
)
