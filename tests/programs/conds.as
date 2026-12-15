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

when { a > 0 -> let from_arm = a + 1 }
when { a < 0 -> let never = 0 }
assert(from_arm == 2, "Expected a definition that is the whole arm of a when")
fn in_fun(n) {
    when { n > 0 -> let seen = n }
    return seen
}
assert(in_fun(3) == 3 and in_fun(0) == nil, "Expected the same in a function")
