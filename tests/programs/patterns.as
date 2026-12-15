# let and var take arrays, maps and objects apart

let pair = [1, 2]
let [a, b] = pair
assert(a == 1 and b == 2, "Expected the two items of an array")

let [head, ...rest] = [1, 2, 3, 4]
assert(head == 1 and str(rest) == "[2, 3, 4]", "Expected the first item and the others")
let [only, ...none] = ["x"]
assert(only == "x" and len(none) == 0, "Expected an empty array when no item is left")
let [...copy] = pair
copy.push(3)
assert(len(copy) == 3 and len(pair) == 2, "Expected the others as an array of their own")
let [] = []

let point = new nil { x: 3, y: 4 }
let { x, y } = point
assert(x == 3 and y == 4, "Expected the properties of an object")
let { x: px, y: py } = ["x": 5, "y": 6, "z": 7]
assert(px == 5 and py == 6, "Expected the keys of a map under other names")
let { gone } = ["gone": nil]
assert(gone == nil, "Expected a key that holds nil to count as there")

let shape = new nil { sides: 0, name: "shape" }
let { sides, name: kind } = new shape { sides: 4 }
assert(sides == 4 and kind == "shape", "Expected a property of a trait")

let row = [7, new nil { name: "ann", tags: ["a", "b"] }, ["at": [8, 9]]]
let [first, { name, tags: [tag, ...more] }, { at: [col, line] }] = row
assert(first == 7 and name == "ann" and tag == "a", "Expected patterns to nest")
assert(str(more) == "[\"b\"]" and col == 8 and line == 9, "Expected patterns to nest in a map")

var [low, high] = [1, 10], { step } = ["step": 2], plain = 0
for low < high { plain += 1; low += step }
assert(low == 11 and plain == 5, "Expected var to make names that can change")

var made = 0
fn make() -> array { made += 1; return [made, made * 2, made * 3] }
let [m1, m2, m3] = make()
assert(made == 1 and m1 + m2 + m3 == 6, "Expected the value to be evaluated once")

let [inc, dec] = [fn (v) { v + 1 }, fn (v) { v - 1 }]
assert(inc(dec(5)) == 5, "Expected functions from a pattern")
let [even, odd] = [
    fn (k) { when { k == 0 -> true, else -> odd(k - 1) } },
    fn (k) { when { k == 0 -> false, else -> even(k - 1) } }
]
assert(even(10) and not even(7), "Expected top level names of a pattern to see each other")

type vec2 = array where len(it) == 2 and type(it[0]) == "number" and type(it[1]) == "number"
fn norm(v: vec2) -> num {
    let [dx, dy] = v
    var { scale } = ["scale": 2]
    scale *= 2
    return (dx * dx + dy * dy) * scale
}
check norm([1, 2]) == 20
check all v: vec2 -> norm(v) >= 0
assert(norm([3, 4]) == 100, "Expected patterns in a function")

fn swap(two: array) -> fn where len(two) == 2 {
    let [left, right] = two
    return fn () { [right, left] }
}
assert(str(swap([1, 2])()) == "[2, 1]", "Expected a function to keep the names of a pattern")

var total = 0
for entry in [[1, ["w": 2]], [3, ["w": 4]]] {
    let [base, { w }] = entry
    total += base * w
}
assert(total == 14, "Expected a pattern in each pass of a loop")
when { total > 0 -> let [in_arm, ...others] = [total] }
assert(in_arm == 14 and len(others) == 0, "Expected a pattern as the whole arm of a when")

let tails = []
for i in 0..3000 {
    let [skip, ...tail] = [i, i + 1, "text {i}"]
    tails.push(tail)
}
assert(tails[2999][0] == 3000 and tails[7][1] == "text 7", "Expected many arrays to survive")
