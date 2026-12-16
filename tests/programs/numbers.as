# arithmetic gives floats that compare equal to integers of the same value

assert(7 / 2 == 3.5, "Expected a float quotient")
assert(6 / 3 == 2, "Expected a float equal to an int")
assert(7 % 4 == 3, "Expected 3")
assert(-7 % 4 == -3, "Expected the sign of the left side")
assert(2 + 3 * 4 == 14, "Expected multiplication first")
assert(1 + 2.5 == 3.5, "Expected a mixed sum")
assert(1 < 1.5, "Expected a mixed comparison")
assert(2 >= 2.0, "Expected equal numbers")
assert(-3 == -3, "Expected negation")
assert(1000000 * 1000 == 1000000000, "Expected integer products")
var x = 5
x *= 2
x -= 3
x /= 2
assert(x == 3.5, "Expected compound assignment")

assert(str(-0.0) == "-0", "Expected the text of negative zero")
assert(str(0 * -1) == "-0", "Expected a product to keep the sign of zero")
assert(1 / num(str(-0.0)) < 0, "Expected the text of negative zero to read back")
assert(1 / num("-0") < 0, "Expected num to keep the sign of zero")
assert(str(-0.0 % 3) == "-0", "Expected a remainder to keep the sign of zero")
assert(str([-0.0]) == "[-0]", "Expected negative zero inside an array")

fn rem(a: num) -> num {
    a % 3
}

assert(str(rem(-0.0)) == "-0", "Expected a function remainder to keep the sign of zero")
assert(str(rem(0)) == "0", "Expected the remainder of zero to be zero")
