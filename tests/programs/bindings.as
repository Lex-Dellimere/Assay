# let binds a constant, var binds a name that can change, and each lives in its block

let a = 42, b = true, n = nil
fn f() -> int { 1 }
fn add(x: num, y: num) -> num { x + y }

assert(a == 42, "Expected a == 42")
assert(b, "Expected b == true")
assert(n == nil, "Expected n to be nil")
assert(f() == 1, "Expected the result 1")
assert(add(a, a) == 84, "Expected the result 84")

var count = 0
count = count + 1
count += 1
assert(count == 2, "Expected a var to change")

var seen = 0
{
    let inner = 5
    seen = inner
}
{
    let inner = 6
    seen += inner
}
assert(seen == 11, "Expected two blocks to each define their own inner")

fn outer_fun() -> int {
    let step = 2
    fn helper(v) { v * step }
    return helper(4)
}
assert(outer_fun() == 8, "Expected a function to see the constants around it")

fn later() -> num { below + 1 }
let below = 41
assert(later() == 42, "Expected a function to use a name defined further down")

fn fact(k: int) -> int where k >= 0 { when { k < 2 -> 1, else -> k * fact(k - 1) } }
assert(fact(5) == 120, "Expected a function to see its own name")
fn local_fact() -> int {
    fn go(k) { when { k < 2 -> 1, else -> k * go(k - 1) } }
    return go(4)
}
assert(local_fact() == 24, "Expected a function defined in a block to see its own name")
