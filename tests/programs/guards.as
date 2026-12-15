# a type says what a parameter or a result must be: a kind, or a named type with a test

fn half(n: num) -> num { n / 2 }
assert(half(3) == 1.5, "Expected a num to pass")

fn nth(items: array, at: int) -> any {
    when { at >= 0 and at < len(items) -> items[at], else -> nil }
}
assert(nth([7, 8], 1) == 8, "Expected an array and an int to pass")

type spot = { at: int }

fn label(name: str, on: bool, extra: map, f: fn, o: record, z: nil, x: any) -> str { name }
assert(label("a", true, [:], half, spot { at: 1 }, nil, 5) == "a", "Expected each kind to pass")

fn size(text: str?) -> int { when { text == nil -> 0, else -> len(text) } }
assert(size(nil) == 0 and size("abc") == 3, "Expected ? to let nil through")

type nat = int where it >= 0
type even = nat where it % 2 == 0
fn halve(n: even) -> nat { n / 2 }
assert(halve(10) == 5, "Expected a type that narrows a narrowed type")

fn pick(n: nat?) -> nat? { n }
assert(pick(nil) == nil and pick(3) == 3, "Expected ? with a named type")

fn greet(name: str, mark: str = "!", times: nat = 1) -> str { (name + mark).repeat(times) }
assert(greet("hi") == "hi!", "Expected the defaults")
assert(greet("hi", "?") == "hi?", "Expected the first default to be replaced")
assert(greet("hi", ".", 2) == "hi.hi.", "Expected both defaults to be replaced")

fn grow(items: array, by: int = len(items)) -> array {
    items.concat(items).slice(0, len(items) + by)
}
assert(
    len(grow([1, 2])) == 4 and len(grow([1, 2], 1)) == 3,
    "Expected a default that reads a parameter"
)

type holder = { base: num }

fn scale(h: holder, k: num) -> num { h.base * k }
assert(holder { base: 3 }.scale(2) == 6, "Expected guards on a method")

type small = int where it < limit
let limit = 10
fn step_up(n: small) -> small? { when { n + 1 < limit -> n + 1, else -> nil } }
assert(step_up(4) == 5 and step_up(9) == nil, "Expected a test that reads a name of the top level")

type whole = int
type count = whole where it >= 0
fn next(n: count) -> whole { n + 1 }
assert(next(0) == 1, "Expected a type that names another type")
