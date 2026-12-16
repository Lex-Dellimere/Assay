# a name bound to itself under a where line
calc1(b) =
    where b >= 1
    b = b
    (2456 wrap 2) >> (-0b110100101100 wrap 5)

keep(b) =
    where b >= 1 and b <= 9
    b = b
    b + 1

print keep(4)
