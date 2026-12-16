pick1(bytes_in) =
    where len(bytes_in) <= 16 bytes
    where len(bytes_in) mod 16 = 0
    a2 = -4 wrap 3
    for i1 in 0b1..- -63 wrap 4 clamp 0..8
        a2 = (a2 + (i1 wrap 7 clamp 0x0..0xff))
    f3 = no
    a5 = 255
    a6 = 0
    for p4 in bytes_in by 16 little
        a7 = 1
        repeat 0x1
            x8 = -7 clamp 0..5
            a7 = a7 + (x8 mod (a5 clamp 1..1048576) clamp -0x10_0000..-0xfff01)
        x9 = (a7 wrap 5) / (a2 + 1) clamp 0..100
        table 0xff - a2 - a7 * 0b100000000 <= 0xb_d42b
            yes -> a5 = a5 & ((a5 | x9) + (a5 + a5)) clamp -1..0
            no -> nothing
        a6 = a6 + (a5 ^ 0x20 wrap 8)
    a11 = 0x0
    for i10 in 0b1..(a2 + a6) wrap 40 clamp 0..3
        a11 = (a11 + (-a6 + (a5 + 0x2919_9d7e)))
    x12 = (-2048 clamp 1..0b1100101) - -a11
    f13 = f3
    table -a5 wrap 7 clamp 1..3
        2 ->
            table 2 - -1 - -x12
                644580398 -> a5 wrap 12 wrap 4
                0x4..0b100000000000011 -> ((a5 - x12) >> (-len(bytes_in) wrap 5))
                16388..0x190e_3fcd -> -a5 wrap 62
                0x190e_3fce..0b1111011010011001101101101111011 -> x12 | x12 clamp -5..0b1011111
                otherwise -> a2 clamp 0xa..265 clamp -5..0x0
        0x1..0b11 ->
            r14 = ((x12 ^ x12) clamp -0x10_0000..-1048571)
            (r14 clamp -100..-99) | (x12 - x12)
        otherwise -> -((a11 clamp -268501008..268501008) * 4095)

fold2(y, b) =
    where 0 <= y and y <= 9
    where b >= 0
    where b <= 1099511627776
    x15 = (y / (y & 15 + 1) clamp 10..0b1010) * (y clamp 255..256 clamp -1..0xfe)
    t16 = table
        (x15 * x15) * (-b wrap 12) /= ~x15 -> x15 + (b wrap 37) clamp -0x64..155
        ~y clamp 255..0b100000000 <= 0xda -> -(x15 / (y + 1))
        otherwise -> ~~b
    table
        b - x15 | (x15 | 0b10100001011010101101) < y + -b ->
            table
                b /= - -0x70d93248a >> 0b110000 -> y
                (0b1000000000000000000001 - y ^ (t16 - x15) <= -x15 wrap 4) and 1405177 > 5 + (b wrap 62 clamp -1..1) -> ~~-9434853934
                -(x15 mod (b clamp 1..3)) >= 1 + 1 -> (x15 wrap 1) >> 33
                otherwise -> -0x1288381 ^ 0b10011000001011111010000101010110011000 + -x15
        (0xff_ffff_ffff & t16 clamp 1..274877906944) + x15 >> (y clamp 0..62) > (0xffff - 0x1000_0001 + t16 & b) -> (b clamp -274877906944..255) + x15 wrap 62
        y > (0xff + y) * (t16 wrap 1) -> x15 & x15 * ~0x4
        otherwise -> (-31 | (16 wrap 12))

blob1 = hex "00 7f ff 00 01 01 ff 00 7f e8 01 7f 00 80 7f a7"
check fold2(1, 1) = 1
print fold2(9, 0), fold2(0, 0)
print pick1(hex "0101"), pick1(hex "")
print pick1(hex "ff 7f 01 81 00 ff ea 9c df ff 56 80 00 7f 7f 00"), pick1(hex "00ff")
print fold2(4, 549755813888), fold2(0, 1)
print pick1(hex "01 7f")
print fold2(0, 1099511627776), pick1(hex "FF800180FF00FF017F01FF7F00FF")
print fold2(3, 243693351789), fold2(1, 1), pick1(blob1)
print 144115188075855873 & (5 | -12913536 wrap 20), (-0b111001001010110110010101100100011111000 & 32 wrap 2) | -(1 + 1)
print fold2(9, 1099511627776)
