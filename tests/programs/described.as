# a file read through its description
use mods.geometry

let p = geometry.point { x: 2, y: 3 }
assert(geometry.area(p.x, p.y) == 6, "Expected the area")
assert(geometry.square(4) == 16, "Expected the square")
