# operators bind in the documented order

let a = 6, b = 3
assert((a & b | 8) == 10, "Expected & to bind tighter than |")
assert(1 + 2 << 1 == 6, "Expected + to bind tighter than <<")
assert((1 << 2 < 5) == true, "Expected << to bind tighter than <")
assert(1 ?? 2 * 3 == 3, "Expected ?? to bind tighter than *")
assert(2 * 3 + 1 == 7, "Expected * to bind tighter than +")
assert(1 < 2 == true, "Expected < to bind tighter than ==")
assert(false and false or true, "Expected and to bind tighter than or")
assert(not 1 == 2, "Expected == to bind tighter than not")
assert(not false and true, "Expected not to bind tighter than and")

var x = 10
x *= 2
x -= 5
x += 1
assert(x == 16, "Expected compound assignment to apply in order")
