# the check pass says what it did with each function and which when arms no call reached

fn sign(n: int) -> int {
    when {
        n < 0 -> -1
        n > 0 -> 1
        n < 0 and n > 0 -> 2
        else -> 0
    }
}

fn answer() -> int { 42 }
fn same(x: any) -> any { x }
fn load(path: str) -> str { (import "fs").read(path) }
fn magic(text: str) -> int { when { text == "magic" -> 1, else -> 0 } }
fn near(n: int) -> int { when { n == 4001 -> 1, n == 4000 -> 2, else -> 0 } }

assert(sign(-3) == -1 and answer() == 42 and same(1) == 1, "expected the functions to run")
