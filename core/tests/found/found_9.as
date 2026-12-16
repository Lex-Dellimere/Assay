pick1(w) =
    x7 = 0x0
    (0xfff | w | (4095 ^ x7) wrap 8) * (w + w clamp 1..2)

scale2(data, b) =
    where len(data) <= 4 bytes
    where b <= 3
    where b >= 0
    a9 = 0b1
    for i8 in -2..0x1c
        a9 = (a9 clamp -2..2048) + pick1(i8 clamp 0..100) & 511 mod (-0xfc8 clamp 1..4096) wrap 62
    x10 = ~a9 wrap 5
    x13 = -(-x10 >> ((-1 clamp 0..1) / (b & 1023 + 1) clamp 0..62))
    x13 & -1000 - len(data) >> 26 + (~x13 clamp 0..100)

