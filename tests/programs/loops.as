# a for with a test runs as an expression and as a statement

let m = 0
var n = 10
var a1 = 0

assert(
    (for n > 0 {
        a1 += n
        n -= 1
    } ?? a1) == 55,
    "Expected 55"
)
