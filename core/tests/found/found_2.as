gauge1(y, x, b) =
    a2 = 0x0
    (2148174945 clamp 255..65790) + (y - a2) clamp -0b1..0

span2(data, m, x) =
    where len(data) <= 16 bytes
    where m > -1099511627777 and m < 1099511627777
    where 0 <= x and x <= 65535
    table gauge1(0b11111 >> 40, -m clamp 0..1099511627776, m clamp 0..1099511627776)
        otherwise -> nothing
    a9 = 0x1
    for p8 in data by 8
        t10 = table -(m & m) clamp 2..5
            0b10 -> gauge1(m wrap 16, m clamp 0..1099511627776, 25134 clamp 0..16777216)
            otherwise -> p8 ^ m + (281474976710655 << (x clamp 0..14) clamp -2305843009213693..2305843009213693952)
    x11 = (m wrap 52) / (a9 & 1023 + 1)
    x11 + gauge1(x, m clamp 0..1099511627776, x)

