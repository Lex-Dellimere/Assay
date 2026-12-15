# a statement ends with its line, and a line goes on by the rules of the reference

type pair = { a: num, b: num }

let a = 1; let b = 2
assert(a + b == 3, "Expected ';' to part two statements on one line")

let sum = a +
    b +
    10
assert(sum == 13, "Expected a line that ends with an operator to go on")

let wide = a
    + b
    * 10
assert(wide == 21, "Expected a line that starts with an operator to go on")

let both = a == 1
    and b == 2
    or false
assert(both, "Expected a line that starts with and or or to go on")

var low = 5
low
-1
assert(low == 5, "Expected a line that starts with - to start a statement")

let items = [3, 1, 2]
let text = items
    .sort()
    .map(fn (v) { v * 2 })
    .join(",")
assert(text == "2,4,6", "Expected a line that starts with a dot to go on")

let first = items
[0]
assert(len(first) == 3, "Expected a line that starts with [ to start a statement")

fn two() -> int { 2 }
let kept = two
(1)
assert(type(kept) == "function", "Expected a line that starts with ( to start a statement")

let spread = [
    1,
    2
]
let total = spread[0] + two(
) + (
    1
        + 1
        - 1
)
assert(total == 4, "Expected a line break inside ( ) and [ ] to end nothing")

var later =
    7
later +=
    1
assert(later == 8, "Expected a line that ends with = to go on")

let one = 1,
    other = 2
assert(one + other == 3, "Expected a line that ends with a comma to go on")

let sign = when {
    low > 0 ->
        "above"
    else -> "below"
}
assert(sign == "above", "Expected a line that ends with -> to go on")

fn pick(n: num) -> str {
    when {
        n < 0 -> return "negative"
        n == 0 -> { return "zero" }
    }
    let word = "positive"; word
}
assert(pick(-1) == "negative" and pick(0) == "zero", "Expected return in an arm")
assert(pick(1) == "positive", "Expected the last expression of a body to be its value")

fn nothing() -> nil { return }
fn stops(from: int) -> int { var n = from; for { when { n > 2 -> break }; n += 1 } n }
assert(nothing() == nil and stops(0) == 3, "Expected return and break alone before a brace")

let caught = try error("no")
    catch e { e.message }
assert(caught == "no", "Expected catch on the next line to go on")

let o = pair {
    a: 1,
    b: 2
}
let { a: oa,
    b: ob } = o
assert(oa + ob == 3, "Expected a line break inside a record and a pattern to end nothing")

assert("{a +
    b}" == "3", "Expected a line break inside the value of a string to end nothing") # a comment
# a comment ends with its line; a ' or a " or a { in it means nothing
assert(len("#") == 1, "Expected # inside a string to be text")
