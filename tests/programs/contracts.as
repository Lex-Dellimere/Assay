# where holds a test on the parameters of a function and gives one on its result

fn clamp(x: num, lo: num, hi: num) -> num
    where lo <= hi
    gives r: lo <= r and r <= hi
{
    when { x < lo -> lo, x > hi -> hi, else -> x }
}

assert(clamp(5, 1, 3) == 3 and clamp(0, 1, 3) == 1 and clamp(2, 1, 3) == 2, "expected clamp")

fn early(n: int) -> int
    gives r: r >= 0
{
    when { n < 0 -> { return 0 }, n > 100 -> { return 100 } }
    return n
}

assert(early(-4) == 0 and early(500) == 100 and early(7) == 7, "expected a test on each return")

fn positive(n: int) -> int where n > 0 { n * 2 }
assert(positive(3) == 6, "expected where alone")

fn words(text: str) -> array
    where len(text) > 0
    gives parts: len(parts) > 0
{
    text.split(" ")
}

assert(words("a b") == ["a", "b"], "expected tests on a function that is not a kernel")

let double = fn (n: int) -> int where n >= 0 gives r: r == n * 2 { n * 2 }
assert(double(4) == 8, "expected tests on a function with no name")

fn outer(n: int) -> int where n >= 0 gives r: r > 0 {
    fn inner(m: int) -> int gives s: s < 0 { return 0 - m }
    return n + inner(1) + 2
}

assert(outer(3) == 4, "expected the return of an inner function to have its own test")
