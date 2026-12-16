scale2(a) =
    a = 0x3
    x2 = 1
    for i3 in 0..a
        a = a ^ (7 + a) & a wrap 1
        x2 = (x2 wrap 16) | ((x2 clamp 1..255) | (x2 wrap 18) * i3) wrap 40
    -~x2 clamp 0b0..0b1

print scale2(1000)
