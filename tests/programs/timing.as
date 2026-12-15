# static makes a value once at load and lazy makes it at its first read
use mods.tables

fn square(n: int) -> int { n * n }

static squares = [0, 1, 2, 3].map(fn (n) { square(n) })
lazy table = build(4)

fn build(n: int) -> [int] {
    let out = []
    for i in 0..n { out.push(i * 10) }
    return out
}

fn tenth(i: int) -> int where i >= 0 and i < 4 { table[i] }

assert(squares == [0, 1, 4, 9], "Expected a static to hold its value")
assert(tenth(2) == 20 and len(table) == 4, "Expected a lazy to make its value")
assert(tables.primes[2] == 5 and tables.big == 1000, "Expected a pub static and a pub lazy")
