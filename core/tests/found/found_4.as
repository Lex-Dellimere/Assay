mask1(bytes_in, n, m) =
    where len(bytes_in) <= 1 bytes and len(bytes_in) mod 2 = 0
    where n >= 0 and n <= 100
    where (m > -1) and (m < 101)
    x1 = (m wrap 40) - ~n
    t4 = table m clamp -1..3
        0x0..0x1 -> 11968159
        0b10..0b11 ->
            r2 = (42578067 wrap 2) & (n wrap 31)
            x1 - (r2 clamp -0x5..-0b100)
        otherwise ->
            table
                x1 << (m clamp 0..21) wrap 62 /= m - ~m and (~m < 8 or -4611686018427387903 & 2147483647 / (m + 1) wrap 16 /= ~(x1 | 3)) ->
                    r3 = -(-5934786 wrap 4)
                    n
                not x1 >> (n wrap 5) = 0xf_ffff_ffff -> m
                ~(n * 0x1_0000) <= n >> (4294967295 & 31) * -n -> (len(bytes_in) + m) / 4095
                otherwise -> m ^ 5 wrap 7
    a6 = 0x0
    for p5 in bytes_in by 2
        a8 = 0x0
        for p7 in bytes_in by 2
            x9 = (-0x3 ^ a8) >> (p5 + p7 clamp 0..62)
            a8 = a8 << (n clamp 0..22) wrap 40
        a6 = a6 + (t4 ^ 70368744177665 | x1 << (0x2000000000000000 clamp 0..21) clamp 1..1152921504606846)
    t10 = table 0x5_f174_ab93 * (a6 wrap 20) clamp -5..0xfa
        0..8 -> t4 wrap 7 wrap 5
        0x9..0b1000101 -> 0x1
        70..86 -> -n
        0b1010111..0xfa -> ~(5988208404 >> 61)
        otherwise -> x1 & 17179869185 & (0x100_0000 * m)
    repeat 40
        a12 = 0
        for p11 in bytes_in by 2
            a12 = a12 + (2097153 ^ (m + m))
        a6 = a6 + (n & t10 * (len(bytes_in) wrap 61 wrap 52) wrap 55)
    (1977576624 & -31 * (t10 wrap 4))

calc2(data, w, x) =
    where len(data) <= 64 bytes
    where w <= 274877906943
    where w >= -288230376151711744
    where x >= -32768 and x <= 5
    x13 = (w clamp 1..8) * w - -w
    x14 = w
    for p15 in data by 8
        x16 = 0b10101110001001
        x14 = (x14 clamp -4398050705412..4398050705412) * (2147483649 wrap 20) clamp -100..1048476
        x13 = x13 ^ ((x13 clamp 1..2305843009213693952) + (x13 wrap 55) + p15) wrap 40
    table
        (x13 clamp 1..1) + (4611686018427387903 & -3 clamp -1152921504606846976..1152921504606846976) <= (1 - 0x100_0000) * (w wrap 3) ->
            r17 = ~w & (x13 + x)
            (x14 clamp 1..0b110) + 2305843009213693953 / 1
        not ((x13 wrap 51) * ~len(data)) = x or (-2147483647 clamp -5..0x5f) + x = 68674246171 -> x13 + -len(data)
        otherwise ->
            table
                len(data) > 0x1_0000 -> w & w - (x wrap 12)
                otherwise -> w

scale3(n, x) =
    where n <= 4611686018427387903
    where n >= -4611686018427387904
    where x > -1 and x < 281474976710656
    t20 = table n
        -0x4000000000000000..0x2e3b0ace60a18bc1 ->
            table x & n | ((n clamp 0..1152921504606846976) - 63) clamp -3..2
                -3 ->
                    table (256 | n clamp -1..2305843009213693952) + (524287 | x) = 0b10000000000000000000000000000000000000000000000000
                        yes -> -2147483647 - (x clamp -0x5..16777211)
                        otherwise -> (n >> 38 >> 62)
                -0x2 ->
                    r18 = 0b10000 clamp 0..16777216
                    (-65535 + 150685) >> (0b100000000000000000000000000000000000000000000000000000000000000 clamp 1..0x65 wrap 5)
                -0x1 ->
                    table ~x
                        -0b1000000000000000000000000000000000000000000000000..-0x9b8fd849dc62 -> 1 + 1
                        -171042111347809..-0x8dd964c7eece -> - -4096 wrap 61
                        -0x8dd9_64c7_eecd..-1 -> 0x3e8
                        otherwise -> -4611686018427387903
                0x0 ->
                    table (n ^ 0b10010100010101110001111 clamp 0..8192) / ((n wrap 57) * 0b111 clamp 1..10)
                        5457 -> 65193100 + x | x
                        0..0x2000 -> n wrap 5 wrap 20
                        otherwise -> x * (n clamp -1..16) * (-n clamp 1..512)
                1 ->
                    r19 = x
                    x
                2 -> n
        0x2e3b_0ace_60a1_8bc2..4611686018427387903 -> - -x
        otherwise -> -(x wrap 12)
    table not (~0b100000000000000000000000000000000000000001 wrap 5 /= 67108865 and ~((t20 & 32767) / (t20 & 65535 + 1)) < 4096)
        no ->
            table
                (t20 clamp -1..1) * ~n > 4611686018427387902 ->
                    a21 = 0x1
                    repeat -(32 wrap 16) clamp 0..8
                        x22 = x
                        t20 = (t20 wrap 57) - ~3 clamp -100..1099511627676
                        a21 = a21 << 0b1001 wrap 8
                (263942988601 clamp 1..0x100) & t20 < ~0x2001 -> return -(0x3f << (t20 & 31))
                ~-0x1fc wrap 5 > 4095 -> t20 = (-0b10100011010111 >> 0)
                otherwise -> nothing
        otherwise -> nothing
    n clamp -100..-95

blob1 = hex ""
blob2 = "_1z.0cz0czx?,.b+- :?_a+a?+,b1, 90b?czz,1!;  8:98+0801cy89!a;x 0_"
blob3 = hex "0100807FFF7F008000FF015FFF65FF7FFF80FFFF807F0071CA80807FFF807FFF01FF7F80000100FFFF7F00FF80017FD300018001BCFF8001800000CD8080FFFF"
blob4 = hex "7F8000F300807F0080FF7F0080907F32217F01FF017F015880007F11017FFF80807FFF207F80FF80807F8001FF7F2C0048FF7F7F0020028001017F018080017F"
blob5 = hex "ffc57f80a19c0098ffffe57f5d00f17f808080ffffff277f"
check mask1(blob1, 13, 60) = 27686072512
print scale3(-2574443540539449329, 120132361758772), mask1(hex "01", 100, 0)
print mask1(hex "", 0, 100)
print scale3(-4611686018427387904, 0)
print calc2(blob5, -144115050636902401, -16382), scale3(18850270023540918, 128293239696998)
print calc2(blob4, -27167883219120742, -11036)
print scale3(4611686018427387903, 0), mask1(hex "01", 100, 100)
print scale3(-1, 140737488355327)
print scale3(4611686018427387903, 281474976710655), mask1(hex "80", 0, 0)
print 0x4 wrap 20, 0b11111 + 0b111100111001010100010001110001100111110 >> (0x3721ff9f & 31) < 198651, -110236401325
print mask1(hex "", 0, 0), mask1(blob1, 13, 60)
print calc2(hex "5D 7F 80 FF 00 59 00 00 00 80 80 FF 7F 00 80 80 80 7F 80 7F 00 FF 80 00 AA 00 7F 80 20 07 00 00 FF 80 80 00 FF 80 FF 00 7F 80 7F 00 01 FF FF 80 80 80 D2 01 7F FF 01 00", -288230376151711744, 5), scale3(-4611686018427387904, 281474976710655), mask1(hex "ff", 0, 1)
print ((-0x8 wrap 8) << (((4391337 - 0x10) >> (-1 clamp -1..254 wrap 5)) clamp 0..31)), 4, 0x3ffffffff & 128
print calc2(hex "", 274877906943, -32768), calc2(hex "7F 00 80 00 08 7F 80 00 7F 2A 22 3E FF 80 00 00 80 80 00 7F 7F 7F 1A 80 7F 1F 01 7F FF 00 80 58 FF 01 25 40 7F 80 FF 01 80 01 EB EF 80 80 7F 7F 01 00 7F FF 7F 01 01 7F E7 FF 01 00 FF 00 80 80", -288230376151711743, 0)
print calc2(hex "00b701ff7fff00ff00008b80daff8a80018e007f0080ff010000800080ffff00ad7f012980fff3000164807ffffc7f8080017f007f01ff00ff0100017f3fff27", 0, 4), scale3(-1, 0)
print mask1(hex "", 50, 50), calc2(blob2, 274877906943, 5), scale3(0, 1)
print scale3(2442112770835421808, 15598458723986), calc2(blob3, -131452158104795292, -5032), calc2(hex "01 5F", -288230376151711744, -32768)
