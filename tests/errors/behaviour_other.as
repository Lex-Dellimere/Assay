# a function is a method of the record type of its first parameter only

type point = { x: num, y: num }
type size = { w: num }

fn norm(v: point) -> num { v.x * v.x + v.y * v.y }

let s = size { w: 1 }
print(s.norm())
