# a record type has named fields, each of a type, and a record is made with the type's name

type point = { x: num, y: num }
let p = point { x: 1, y: 2 }
assert(p.x == 1 and p.y == 2, "Expected the fields to read")
assert(p == point { x: 1, y: 2 }, "Expected equal fields to make equal records")
assert(p != point { x: 1, y: 3 }, "Expected different fields to make different records")
assert(point { y: 2, x: 1 } == p, "Expected the order of a literal not to matter")

p.x = 5
assert(p.x == 5, "Expected a field to take a new value")
p.y += 1
assert(p.y == 3, "Expected a compound assignment to a field")

fn show(value) { "{value}" }
assert(show(p) == "point \{ x: 5, y: 3 }", "Expected a record to print with its type and fields")

type user = {
    name: str
    age: int
    nick: str?
}
let u = user { name: "ann", age: 30, nick: nil }
assert(u.nick == nil and u.name == "ann", "Expected fields one to a line")
assert(
    show(u) == "user \{ name: \"ann\", age: 30, nick: nil }",
    "Expected strings to be quoted"
)

type size = int where it > 0 and it < 100
type box = { w: size, h: size }
let b = box { w: 3, h: 4 }
b.w = 99
assert(b.w == 99, "Expected a field of a narrowed type to take a value that fits")

type line = { from: point, to: point }
let l = line { from: point { x: 0, y: 0 }, to: point { x: 1, y: 1 } }
l.to.x = 4
assert(
    l.to.x == 4 and l == line { from: point { x: 0, y: 0 }, to: point { x: 4, y: 1 } },
    "Expected nesting"
)
assert(
    show(l) == "line \{ from: point \{ x: 0, y: 0 }, to: point \{ x: 4, y: 1 } }",
    "Expected a nested print"
)

fn norm(v: point) -> num { v.x * v.x + v.y * v.y }
assert(norm(point { x: 3, y: 4 }) == 25, "Expected a parameter typed by a record")

fn same(v: box) -> box { box { w: v.w, h: v.h } }
assert(same(b) == b, "Expected a result typed by a record")

let kept = [point { x: 1, y: 1 }, point { x: 2, y: 2 }]
assert(kept[1].x == 2 and kept.map(fn (v) { v.x }) == [1, 2], "Expected records in an array")
