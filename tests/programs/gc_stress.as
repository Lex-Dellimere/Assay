# garbage is collected while live records, closures and arrays survive

type piece = { a: int, b: [int] }
type link = { v: int, next: link?, f: fn }

fn keep(v: any) -> fn {
    fn get() { v }
    return get
}

var i = 0
var head = nil
for i < 30000 {
    let junk = piece { a: i, b: [i, i + 1, i + 2] }
    when {
        i % 3 == 0 -> { head = link { v: i, next: head, f: keep(junk) } }
        else -> { }
    }
    i += 1
}

var node = head
var same = true
var sum = 0
var count = 0
for node != nil {
    let held = node.f()
    count += 1
    sum += held.a % 100
    when { held.a != node.v -> { same = false }, else -> { } }
    node = node.next
}
assert(count == 10000, "Expected 10000 survivors")
assert(sum == 495000, "Expected the survivor values to be intact")
assert(same, "Expected closures to keep their captured records")

fn depth(n: int) -> int where n >= 0 { when { n == 0 -> 0, else -> 1 + depth(n - 1) } }
assert(depth(1000) == 1000, "Expected deep recursion")
