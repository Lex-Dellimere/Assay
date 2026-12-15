# calls, indexes and properties chain, unary operators nest and functions go where values go

fn twice(f: fn) -> fn { fn (v) { f(f(v)) } }
assert(twice(fn (k) { k + 1 })(5) == 7, "Expected a call on the result of a call")

let table = new nil { rows: [[1, 2], [3, 4]], get: fn (row) { self.rows[row] } }
assert(table.get(1)[0] == 3, "Expected an index on the result of a method")
assert(table.rows[0].concat([9]).reverse()[0] == 9, "Expected methods to chain")
assert((fn (a, b) { a * b })(6, 7) == 42, "Expected a call on a function in parentheses")

assert(not false and not not true, "Expected ! to flip a boolean")
assert(table != nil, "Expected ! in front of ?")
assert(- -3 == 3 and -len("abc") == -3 and ~-1 == 0, "Expected unary operators to nest")
assert((not 1 > 2) == true, "Expected ! to give a boolean")

var handler = nil
handler = fn (v) { v * 2 }
assert(handler(4) == 8, "Expected a function on the right of an assignment")
fn make() -> fn { return fn () { "made" } }
assert(make()() == "made", "Expected a function after return")
let pick = when { true -> fn () { 1 }, else -> fn () { 2 } }
assert(pick() == 1, "Expected a function as a when value")

fn nothing() -> nil { return }
assert(nothing() == nil, "Expected return alone to give nil")
var n = 0
for { n += 1; when { n > 2 -> { break } } }
assert(n == 3, "Expected break alone to leave the loop")

assert(0xff == 255 and 0xFF == 255 and "\x41\x6a" == "Aj", "Expected hex digits in either case")

let empty = new nil { }
let child = new empty { own: 1 }
assert(child.own == 1, "Expected an object with no properties as a trait")

let r = for i in 0..3 { when { i == 1 -> { break i * 10 } } } ?? -1
assert(r == 10, "Expected a for loop inside an expression")
