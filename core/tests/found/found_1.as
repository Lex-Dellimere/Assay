step1(k) =
    0

mix2(bytes_in, x) =
    where len(bytes_in) <= 2 bytes
    where x <= 100
    where x >= -1000
    x3 = x << (-x & 31)
    a5 = 0
    for p4 in bytes_in by 4
        t6 = table
            otherwise -> x
        table -(t6 + x) >= x & x * (63 mod (t6 & 134217727 + 1)) and (-0x41 wrap 3) - (x + 1) > 0xa
            yes -> a5 = a5 - (p4 << (p4 wrap 5) | step1(a5)) wrap 3
            no -> nothing
    x3

