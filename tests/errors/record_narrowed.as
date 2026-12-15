# assigning a field tests the type of the field, including its condition

type size = int where it > 0
type box = { w: size }
let b = box { w: 1 }
b.w = 0
print(b)
