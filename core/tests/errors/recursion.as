down(n) =
    where n >= 0 and n <= 10
    table n
        0 -> 0
        otherwise -> down(n - 1)
print down(3)
