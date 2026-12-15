# calls nest far deeper than the starting stack and the stack stays correct

fn depth(n: int) -> int where n >= 0 { when { n == 0 -> 0, else -> 1 + depth(n - 1) } }
assert(depth(50000) == 50000, "Expected a deep recursion to finish")

fn sum(n: int, acc: int) -> int where n >= 0 { when { n == 0 -> acc, else -> sum(n - 1, acc + n) } }
assert(sum(1000, 0) == 500500, "Expected accumulating recursion to add up")

fn make(n: int) -> fn {
    let keep = n
    fn get() { keep }
    return get
}
var items = [nil, nil, nil], i = 0
for i < 3 { items[i] = make(i); i += 1 }
fn walk(n: int) -> any where n >= 0 { when { n == 0 -> items[2](), else -> walk(n - 1) } }
assert(walk(30000) == 2, "Expected closures to survive stack growth")
