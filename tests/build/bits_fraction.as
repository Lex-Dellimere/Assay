# a bit operator faults for a fraction in fixed code

fixed fn low(x: u32) -> num { x & 255 }

var half = 3
half = half + 0.5
print(low(3))
print(half & 1)
