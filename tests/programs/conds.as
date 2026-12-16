# when picks the first arm whose test is true, as an expression and as a statement

let a = 1, b = -3
var test2 = nil
var test1 = nil

test1 = when {
    b > 0 -> 1
    b < 0 -> -1
    else -> 0
}

assert(test1 == -1, "Expected -1")

when {
    a < 0 -> {
        test2 = -1
    }
    a > 0 -> {
        test2 = 1
    }
    else -> {
        test2 = 0
    }
}

assert(test2 == 1, "Expected 1")

var from_arm = 0
when { a > 0 -> for i in 1..3 { let twice = i * 2; from_arm += twice } }
when { a < 0 -> for i in 1..3 { let never = i; from_arm += never } }
assert(from_arm == 6, "Expected a bare arm to hold a loop that defines and uses a name")
fn in_fun(n: num) -> num {
    var got = -1
    when { n > 0 -> for i in 0..1 { let seen = n + i; got = seen } }
    return got
}
assert(in_fun(3) == 3 and in_fun(0) == -1, "Expected the same in a function")

fn sign(n: num) -> int {
    when {
        n < 0 -> -1
        n > 0 -> 1
        else -> 0
    }
}
assert(
    sign(-5) == -1 and sign(5) == 1 and sign(0) == 0,
    "Expected a when that ends a body to give its value"
)

fn label(n: num) -> str {
    when { n > 0 -> { let twice = n * 2; "big {twice}" }, else -> "small" }
}
assert(label(2) == "big 4" and label(0) == "small", "Expected the last expression of an arm block")

fn nested(n: num) -> str? {
    try {
        when { n > 0 -> "plus", else -> error("no") }
    } catch e {
        when { e.message == "no" -> "caught" }
    }
}
assert(nested(1) == "plus" and nested(0) == "caught", "Expected a when to give the value of a try")

var count = 0
fn note(n: num) -> nil {
    when { n > 0 -> { count += n } }
    nil
}
note(0)
note(2)
assert(count == 2, "Expected a when that is a statement to need no true arm")
when { false -> count += 1 }
try { when { false -> count += 1 } } catch e { count = -1 }
assert(count == 2, "Expected a when in a try that is a statement to need no true arm")
when { count == 2 -> { count += 1 } count == 3 -> { count += 10 } else -> { count = 0 } }
assert(count == 3, "Expected arms that are blocks to need no commas")
let chosen = when { count == 3 -> "three", else -> "other" }
assert(chosen == "three", "Expected arms parted by commas on one line")
