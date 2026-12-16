# arrays hold items by index and share them through every alias

let grid = [[1, 2], [3, 4]]
assert(grid[1][0] == 3, "Expected nested items")
let row = grid[0]
row[1] = 12
assert(grid[0][1] == 12, "Expected the row to be shared")

let seq = [10, 20, 30]
var i = 0
var sum = 0
for i < 3 { sum += seq[i]; i += 1 }
assert(sum == 60, "Expected 60")
assert(seq[2 / 2] == 20, "Expected a computed whole index")
seq[i - 1] = 5
assert(seq[2] == 5, "Expected an indexed write")
seq[i - 3 + 1] = seq[0] + seq[1]
assert(seq[1] == 30, "Expected a computed key and value")

# arrays and maps are equal when what they hold is equal
assert([1, 2] == [1, 2] and [1, 2] != [2, 1] and [] == [], "Expected arrays to compare by items")
assert(
    [1, [2, "a"]] == [1, [2, "a"]] and [1, [2]] != [1, [3]],
    "Expected nested arrays to compare"
)
assert(["a": 1, "b": [2]] == ["b": [2], "a": 1], "Expected maps to compare by entries")
assert(["a": 1] != ["a": 2] and ["a": 1] != ["b": 1] and [:] != [], "Expected unequal maps")
assert(
    [[1], [2]].has([2]) and [[1], [2]].find([2]) == 1,
    "Expected has and find to compare items"
)

fn layered(n: int) -> any {
    var x = [1]
    for step in 0..n { x = [x, x] }
    return x
}
assert(layered(40) == layered(40), "Expected arrays with shared parts to compare once per part")
assert(layered(40) != layered(39), "Expected arrays of other depths to differ")
let ring = [1]
ring.push(ring)
let loop = [1]
loop.push(loop)
assert(ring == loop, "Expected two arrays that hold themselves in the same shape to be equal")

let order = [5, 3, 8, 1, 9, 2, 7, 4, 6, 0, 11, 15, 13, 12, 14, 10]
var asked = 0
let stopped = try order.sort(fn (a: num, b: num) -> bool {
    asked += 1
    when { asked == 10 -> error("stop") }
    a < b
}) catch e { e.message }
assert(stopped == "stop", "Expected the failure of less to pass through sort")
assert(order == [5, 3, 8, 1, 9, 2, 7, 4, 6, 0, 11, 15, 13, 12, 14, 10], "Expected sort to leave it")
