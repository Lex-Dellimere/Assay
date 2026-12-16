layout status little
    ready      1
    divisor    15   >= 1

set(word, d) =
    where d >= 0 and d <= 100
    status(word, divisor: d)

print set(1, 5)
