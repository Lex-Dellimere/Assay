# many short lived strings are collected and the live ones keep their text

let keep = "keeper" + "!"
var i = 0
var total = 0
for i < 60000 {
    let s = "item {i} of {"sixty thousand"}"
    total += len(s)
    i += 1
}
assert(keep == "keeper!", "Expected a live string to survive collections")
assert(total > 600000, "Expected every string to have its length")

var long = "x"
i = 0
for i < 18 { long = long + long; i += 1 }
assert(len(long) == 262144, "Expected doubling to reach 2 to the power 18 bytes")
assert(long[262143] == 'x', "Expected the last byte to be there")
