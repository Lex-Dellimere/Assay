# a record has no field that its type lacks

type point = { x: num, y: num }
let p = point { x: 1, y: 2, z: 3 }
print(p)
