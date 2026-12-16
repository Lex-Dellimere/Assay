# a shift count above 32 faults in fixed code

var n = 32
print(1 << n)
n = n + 1
print(1 << n)
