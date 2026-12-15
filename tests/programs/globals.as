# top level names are shared by every function and a local of the same name hides them

var hits = 0
fn touch() {
    hits += 1
    return hits
}
touch()
touch()
assert(hits == 2, "Expected a function to change a top level name")

fn later() { defined_below * 2 }
let defined_below = 21
assert(later() == 42, "Expected a name defined further down to be visible")

fn outer() {
    let base = 7
    fn inner() { base + hits }
    return inner()
}
assert(
    outer() == 9,
    "Expected a function to see the names of the function and of the file around it"
)

let box = new nil { value: 1 }
fn bump() { box.value = box.value + 1 }
bump()
bump()
assert(box.value == 3, "Expected shared objects to change through a function")
