# a task reads a let of the top level that reaches the world
use math

let r = math.random()
fn work() -> num { r }
print(spawn work().wait())
