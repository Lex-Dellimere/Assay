f(n) =
    where n >= 0 and n <= 10
    k = n
    repeat k
        k = (k + 1) clamp 0..5
    k

g(data, other) =
    where len(data) <= 4 bytes and len(other) = 4 bytes
    sum = 0
    for b in data by 8
        sum = sum + b
        data = other
    sum

print f(0), f(1), f(3), f(10)
print g(hex "01 02 03 04", hex "10 20 30 40"), g(hex "01 02", hex "10 20 30 40")
