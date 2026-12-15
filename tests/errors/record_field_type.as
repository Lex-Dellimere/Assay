# a field must be of its type

type point = { x: num, y: num }
let p = point { x: 1, y: "two" }
print(p)
