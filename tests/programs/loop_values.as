# a for gives nil, or the value of the break that ended it

var n = 3
let untouched = for n > 0 { n -= 1 }
assert(untouched == nil, "Expected nil from a loop that its test ends")

let found = for { break 41 + 1 }
assert(found == 42, "Expected the break value")

var i = 0
let last = for i < 5 {
    i += 1
    when {
        i == 2 -> { continue }
        else -> { }
    }
}
assert(last == nil, "Expected continue to leave the value nil")
assert(i == 5, "Expected the loop to run to the end")

var a = 0
var outer = 0
var inner = 0
for a < 3 {
    var b = 0
    for b < 4 {
        when { b == 2 -> { break nil }, else -> { } }
        inner += 1
        b += 1
    }
    outer += 1
    a += 1
}
assert(outer == 3, "Expected 3 outer passes")
assert(inner == 6, "Expected break to leave only the inner loop")
