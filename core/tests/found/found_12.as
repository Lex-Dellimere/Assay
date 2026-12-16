pick1(d) =
    where len(d) <= 2 bytes
    t2 = table 2 * len(d) wrap 20 >= 0x2 - 0xff clamp -100..155
        no ->
            table 255 | 2305843009213693952 | (96704454 | -1914171) = 981 wrap 31 and not -5 wrap 16 = (2 wrap 3) - (7 wrap 4)
                yes -> -~-255
                otherwise -> -0b10 wrap 8
        otherwise ->
            r1 = 0xd183c mod 65535 & -4398046511105
            r1
    x3 = t2
    a5 = 0x0
    for i4 in 0..(t2 >> 0x33 wrap 16) mod ((-x3 wrap 19) | 1) clamp 0..3
        a5 = a5 & ((t2 clamp -0x64..-95) << 0x20) wrap 62
    table (0x7fff_ffff / 0b11110111101 mod (~a5 clamp 1..255)) = a5 or a5 >= 255 or (0b1000000000000000000001 - len(d)) ^ (t2 * (a5 wrap 44)) >= a5 ^ a5
        yes -> b6 = t2
        otherwise -> b6 = ~- -1623155
    table (b6 - b6) & 1000
        87 ->
            table ~x3 clamp 10..265 clamp -3..4
                otherwise -> return (0b1010 clamp 0..1099511627776) & -a5
        0..1000 -> a5 = b6
        otherwise ->
            for p7 in d by 8
                x3 = x3 - (-3911149739 wrap 31) / ((-b6 wrap 1) | 1)
    (a5 clamp 0..268435456) / (t2 clamp 1..10) wrap 12

pick2(a, b) =
    where a >= -2147483648 and a <= 1000
    where b > -2 and b < 2147483648
    x8 = 0b1000000000000 clamp 1..0x6 clamp -0x1..4 wrap 16
    a10 = 0b10000000000000000000000000000000 << (4096 wrap 5)
    for i9 in 0x1..-0x7 clamp -0x5..1099511627771 wrap 16 clamp 0..20
        table
            -~0x1 >= 0b1111101010110010000111110100101011 -> nothing
            otherwise -> nothing
        a12 = 4294967295 * 210542
        for i11 in 1..0x2
            x13 = -~x8
            a12 = a12 >> 17 wrap 8
        table -(b << (b & 31)) >= b & a12 & 0b1000000000001 or a <= 1
            yes -> a10 = a10 + (x8 wrap 1)
            no -> nothing
    t14 = table x8 clamp -0x1..0x63 = a10
        yes -> x8 | x8 clamp 0b1..0x2
        no -> (7 ^ 0b10) mod ((b - x8 wrap 8) | 1)
    a16 = 0x3 clamp 255..0x163
    for i15 in 1..a10 & (4611686018427387903 wrap 31) clamp 0..3
        a16 = a16 ^ i15 wrap 8
    a17 = 0b0
    a18 = -0x1
    repeat 40
        x19 = ((a18 clamp -1048576..-983041) & 0x11b85e2)
        a17 = a17 + (b * 4095 wrap 1) mod (x19 * -262143 clamp 1..255)
        a18 = (a18 & ((b wrap 11) mod 65535 * (a18 wrap 2))) wrap 40
    (0b1111 - a16) * (a17 + t14)

blob1 = hex "FF"
blob2 = hex ""
check pick1("9_") = 621
check pick2(-1073741324, 1073741823) = -1200
print pick2(-1529813853, 1687471929), pick2(-2147483648, -1)
print ~(-0xffffffff clamp -5..-4), 0b101110110111, 134217728 = -94
print pick1(blob2), pick2(1000, 2147483647)
print pick2(-1073741324, 1073741823)
print pick1("?")
print pick2(-1, 0)
print pick1("9_"), pick2(1000, -1)
print -82744286048 clamp 0x0..1 > 0x1f, - -2838781905 <= 0b10100010110011001110101111
print pick1(hex ""), pick1(blob1), pick2(-2147483648, 2147483647)
print pick2(-2147483647, 1)
