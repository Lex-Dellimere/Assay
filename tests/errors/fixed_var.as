# fixed code reads no var outside it

var count = 0

fixed fn shifted(n: num) -> num { n + count }

print(shifted(1))
