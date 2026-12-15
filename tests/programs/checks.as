# the check pass tries guarded functions on small values and runs each check before the program

type nat = int where it >= 0
type word = str where len(it) > 0 and not it.has(" ")

fn fact(n: nat) -> nat { when { n == 0 -> 1, else -> n * fact(n - 1) } }
fn shout(s: word) -> word { s.upper() + "!" }
fn clamp(n: num, low: num = 0, high: num = 1) -> num {
    when {
        n < low -> low
        n > high -> high
        else -> n
    }
}
fn safe_first(items: array) -> any { when { len(items) == 0 -> nil, else -> items[0] } }
fn must_be_set(key: str, table: map) -> any { table[key] ?? error("no " + key, "missing") }

check fact(5) == 120
check shout("hey") == "HEY!"
check clamp(5) == 1 and clamp(-5) == 0 and clamp(0.5) == 0.5
check all n: nat -> fact(n + 1) == (n + 1) * fact(n)
check all n: num, low: num, high: num -> low > high or clamp(n, low, high) >= low
check all items: array -> safe_first(items) == nil == (len(items) == 0)

var runs = 0
fn counted(n: int) -> int { runs += 1; return n }
counted(1)
assert(runs == 1, "Expected the check pass to leave no trace in the program")

fn needs_world(path: str) -> str { (import "fs").read(path) }
fn loud(n: int) -> int { print("never printed by a check {n}"); return n }
check loud(2) == 2
