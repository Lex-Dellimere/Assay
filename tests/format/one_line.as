# a statement that ends in a brace takes the next statement on its line
fn add(a: num, b: num) -> num { a + b } fn twice(a: num) -> num { add(a, a) }
var n = 0
for n < 3 { n += 1 } when { n == 3 -> { print("three") } else -> { print("other") } }
{ print(add(1, 2)) } print(twice(4)); print(n)
let held = try { 1 } catch e { 2 }; print(held)
