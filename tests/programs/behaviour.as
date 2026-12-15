# v.f(a) calls f(v, a) when v is a record and f is a top level function that takes that record first

type point = { x: num, y: num }
type size = { w: num }

fn norm(v: point, k: num = 1) -> num { (v.x * v.x + v.y * v.y) * k }
fn grow(s: size, by: num) -> size { size { w: s.w + by } }
fn shift(v: point, dx: num, dy: num) -> point { point { x: v.x + dx, y: v.y + dy } }

let a = point { x: 3, y: 4 }
assert(a.norm() == 25 and a.norm(2) == 50, "expected a call with and without the default")
assert(a.norm() == norm(a), "expected the method to be the function")
assert(size { w: 1 }.grow(2) == size { w: 3 }, "expected a method of another record")
assert(a.shift(1, 1).shift(1, 1) == point { x: 5, y: 6 }, "expected calls to chain")

let items = [point { x: 1, y: 0 }, point { x: 0, y: 2 }]
assert(items.map(fn (v) { v.norm() }) == [1, 4], "expected a method inside a function")

type tool = { name: str, run: fn }
fn run(u: tool) -> str { "method" }
let saw = tool { name: "saw", run: fn () { "field" } }
assert(saw.run() == "field", "expected a field to come before a method")
