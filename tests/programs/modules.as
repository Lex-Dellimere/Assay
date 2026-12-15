# use runs a file once and its pub names are read with its name in front
use mods.shapes
use mods.user

assert(shapes.area(3, 4) == 12, "Expected a function of the file")
assert(shapes.square(5) == 25, "Expected a function to see the names of its own file")
assert(user.double_area(2, 3) == 12, "Expected a file to use another file")
assert(shapes.runs() == 1, "Expected the file to run once")

fn in_fun() -> num { shapes.area(1, 1) }
assert(in_fun() == 1, "Expected a pub name inside a function")

fn far(at: shapes.point) -> bool { shapes.norm(at) > 10 }
let p = shapes.point { x: 3, y: 4 }
assert(far(p) and p.norm() == 25, "Expected a pub record type and its method")
assert(shapes.left != shapes.right and str(shapes.left) == "left", "Expected pub alternatives")
assert(shapes.point.fields == ["x", "y"], "Expected the description of a pub type")
