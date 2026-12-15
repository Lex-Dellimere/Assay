# a guard says what a parameter or a result must be: a kind, or a function that tests it

fn half(n: num) -> num { n / 2 }
assert(half(3) == 1.5, "Expected a num to pass")

fn nth(items: array, at: int) { when { at >= 0 and at < len(items) -> items[at], else -> nil } }
assert(nth([7, 8], 1) == 8, "Expected an array and an int to pass")

fn label(name: str, on: bool, extra: map, f: fn, o: object, z: nil, x: any) { name }
assert(label("a", true, [:], half, new nil { }, nil, 5) == "a", "Expected each kind to pass")

fn size(text: str?) -> int { when { text == nil -> 0, else -> len(text) } }
assert(size(nil) == 0 and size("abc") == 3, "Expected ? to let nil through")

fn nat(n: int) { n >= 0 }
fn even(n: nat) { n % 2 == 0 }
fn halve(n: even) -> nat { n / 2 }
assert(halve(10) == 5, "Expected a guard that is a function, itself guarded by another")

fn pick(n: nat?) -> nat? { n }
assert(pick(nil) == nil and pick(3) == 3, "Expected ? with a guard by name")

fn greet(name: str, mark: str = "!", times: nat = 1) { (name + mark).repeat(times) }
assert(greet("hi") == "hi!", "Expected the defaults")
assert(greet("hi", "?") == "hi?", "Expected the first default to be replaced")
assert(greet("hi", ".", 2) == "hi.hi.", "Expected both defaults to be replaced")

fn grow(items: array, by = len(items)) { items.concat(items).slice(0, len(items) + by) }
assert(
    len(grow([1, 2])) == 4 and len(grow([1, 2], 1)) == 3,
    "Expected a default that reads a parameter"
)

let method_holder = new nil {
    scale: fn (k: num) -> num { self.base * k },
    base: 3
}
assert(method_holder.scale(2) == 6, "Expected guards on a method")

fn inner_guard() {
    fn small(n: int) { n < 10 }
    fn use(n: small) { n + 1 }
    return use(4)
}
assert(inner_guard() == 5, "Expected a guard defined inside a function")
