# closures capture variables, and each call of a function makes its own variables

fn counter() -> fn {
    var n = 0
    fn next() {
        n = n + 1
        return n
    }
    return next
}

let a = counter(), b = counter()
a()
a()
assert(a() == 3, "Expected a counter to reach 3")
assert(b() == 1, "Expected counters to be independent")

var total = 0
fn add(x: num) -> num {
    total = total + x
    return total
}
add(5)
assert(add(7) == 12, "Expected the captured variable to accumulate")
assert(total == 12, "Expected the outer variable to change")

fn twice(f: fn) -> fn {
    fn apply(x) { f(f(x)) }
    return apply
}
fn inc(x: num) -> num { x + 1 }
let inc2 = twice(inc)
assert(inc2(5) == 7, "Expected nested closures to compose")

fn make_pair() -> array {
    var v = 0
    fn set(x) { v = x }
    fn get() { v }
    return [set, get]
}
let pair = make_pair()
let setter = pair[0], getter = pair[1]
setter(9)
assert(getter() == 9, "Expected two closures to share one variable")

fn keep(v: any) -> fn {
    fn get() { v }
    return get
}
var fs = [nil, nil, nil], i = 0
for i < 3 { fs[i] = keep(i * 10); i += 1 }
assert(fs[0]() == 0, "Expected 0")
assert(fs[1]() == 10, "Expected 10")
assert(fs[2]() == 20, "Expected 20")

var shared = [nil, nil], j = 0
for j < 2 {
    let k = j * 10
    shared[j] = fn () { k }
    j += 1
}
assert(
    shared[0]() == 0 and shared[1]() == 10,
    "Expected each pass of a block to have its own names"
)

let counters = []
for step in 1..4 {
    var reached = 0
    counters.push(fn () { reached += step; return reached })
}
counters[0]()
assert(
    counters[0]() == 2 and counters[2]() == 3,
    "Expected each closure to keep its own variable"
)

let made = []
for x in [1, 2, 3] {
    made.push(fn () { x })
    when { x > 0 -> continue, else -> nil }
}
assert(made.map(fn (f: fn) -> any { f() }) == [1, 2, 3], "Expected continue to keep each item")
let named = []
for k, v in ["a": 1, "b": 2] {
    named.push(fn () { k })
    when { v > 0 -> continue, else -> nil }
}
assert(named.map(fn (f: fn) -> any { f() }) == ["a", "b"], "Expected continue to keep each key")
