# assigning a field tests its type

type point = { x: num, y: num }
let p = point { x: 1, y: 2 }
p.y = "two"
print(p)
