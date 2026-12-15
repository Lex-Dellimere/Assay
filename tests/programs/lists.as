# arrays grow, shrink, search, copy and sort through their methods

let a = []
assert(len(a) == 0, "Expected an empty array")
a.push(1).push(2, 3)
assert(len(a) == 3 and a[2] == 3, "Expected push to add every argument and give the array")
assert(a.pop() == 3 and len(a) == 2, "Expected pop to take the last item")
assert([].pop() == nil, "Expected pop of an empty array to give nil")

a.insert(0, 9)
a.insert(3, 7)
assert(str(a) == "[9, 1, 2, 7]", "Expected insert at the start and at the end")
assert(a.remove(1) == 1 and str(a) == "[9, 2, 7]", "Expected remove to give the item it takes")

let s = [0, 1, 2, 3, 4]
assert(str(s.slice(1, 3)) == "[1, 2]", "Expected a slice from 1 up to 3")
assert(str(s.slice(3)) == "[3, 4]", "Expected a slice to the end")
assert(str(s.slice(-2)) == "[3, 4]", "Expected a negative start to count from the end")
assert(str(s.slice(1, -1)) == "[1, 2, 3]", "Expected a negative end to count from the end")
assert(len(s.slice(4, 2)) == 0, "Expected an empty slice when the end is before the start")
assert(len(s.slice(0, 99)) == 5, "Expected a slice to stop at the end")
assert(str(s.concat([5, 6])) == "[0, 1, 2, 3, 4, 5, 6]", "Expected concat to join two arrays")
assert(len(s) == 5, "Expected slice and concat to leave the array as it was")

assert(s.find(3) == 3, "Expected the index of an item")
assert(s.find(9) == nil, "Expected nil for a missing item")
assert(s.find(0, 1) == nil, "Expected find to start at the given index")
assert(s.has(4) and not s.has(5), "Expected has to test for an item")
assert(["a", "b"].has("a" + ""), "Expected has to compare strings by text")

assert([1, "b", nil, true].join(", ") == "1, b, nil, true", "Expected join with a separator")
assert([1, 2].join() == "12", "Expected join with no separator")
assert(str([1, 2, 3].reverse()) == "[3, 2, 1]", "Expected reverse in place")
assert(len([1, 2].clear()) == 0, "Expected clear to empty the array")

let array = import "array"
let filled = array.fill(3, "x")
assert(str(filled) == "[\"x\", \"x\", \"x\"]", "Expected fill to repeat a value")
assert(len(array.fill(0)) == 0, "Expected fill of zero items")

assert(str([3, 1, 2].sort()) == "[1, 2, 3]", "Expected numbers in order")
assert(str(["b", "c", "a"].sort()) == "[\"a\", \"b\", \"c\"]", "Expected strings in order")
assert(str([3, 1, 2].sort(fn (x, y) { x > y })) == "[3, 2, 1]", "Expected the given order")
let people = [["ann", 30], ["bob", 25], ["cy", 30], ["di", 25]]
people.sort(fn (x, y) { x[1] < y[1] })
assert(people.map(fn (p) { p[0] }).join(" ") == "bob di ann cy", "Expected a stable sort")
var big = [], seed = 7
for i in 0..1000 {
    seed = (seed * 1103515245 + 12345) % 2147483648
    big.push(seed % 1000)
}
big.sort()
var ordered = true
for i in 1..1000 { when { big[i - 1] > big[i] -> { ordered = false } } }
assert(ordered and len(big) == 1000, "Expected 1000 numbers in order")

let nums = [1, 2, 3, 4]
assert(str(nums.map(fn (x) { x * x })) == "[1, 4, 9, 16]", "Expected map")
assert(str(nums.filter(fn (x) { x % 2 == 0 })) == "[2, 4]", "Expected filter")
assert(nums.fold(fn (acc, x) { acc + x }, 0) == 10, "Expected fold")
assert(nums.any(fn (x) { x > 3 }) and not nums.any(fn (x) { x > 4 }), "Expected any")
assert(nums.all(fn (x) { x > 0 }) and not nums.all(fn (x) { x > 1 }), "Expected all")
var seen = 0
nums.each(fn (x) { seen += x })
assert(seen == 10, "Expected each to call the function with every item")

assert(str([1, [2, [3]], "t"]) == "[1, [2, [3]], \"t\"]", "Expected nested arrays as text")
assert(type([]) == "array", "Expected the type of an array")
let loop_back = [1]
loop_back.push(loop_back)
assert(len(str(loop_back)) > 0, "Expected an array that holds itself to have text")
