# what counts as a use of a name, and which names may stay unused

let spare = 1
var idle = 2

fn make_reader() -> fn {
    let held = 7
    return fn () { held }
}
assert(make_reader()() == 7, "Expected a read by a closure to count as a use")

fn make_counter() -> fn {
    var ticks = 0
    return fn () { ticks += 1; return ticks }
}
let tick = make_counter()
tick()
assert(tick() == 2, "Expected an assignment by a closure to count as a change")

fn spin(times: int) -> int {
    var turns = 0
    for i in 0..times { turns += 1 }
    return times
}
assert(spin(3) == 3, "Expected a compound assignment to read its name")

fn last_of(items: array) -> any {
    var last = nil
    for item in items { last = item }
    return last
}
assert(last_of([4, 5]) == 5, "Expected an assigned var that is read to load")

type sort_of = { kind: str }

fn make_child() -> record {
    let base = sort_of { kind: "base" }
    return base
}
assert(make_child().kind == "base", "Expected a record name to count as a use")

fn ignore(left: any, right: any) -> int { 1 }
let safe = try error("stop") catch problem { 0 }
for index, entry in [1] { }
assert(ignore(1, 2) + safe == 1, "Expected parameters, loop names and catch names to stay unused")
