scale1(b, w, q) =
    where b >= 0 and b <= 9
    where (w >= 0 and w <= 4095)
    where q >= -1048576 and q <= 1048576
    x1 = 0xffffffff
    table
        w = 5 or - -3 & (w clamp -1..1099511627775) = (-x1 + ~b) -> x1 = 2 << 29 + (w ^ x1)
        ((0x3fff_ffff_ffff_ffff wrap 24) * -x1) > w << 31 / ((w wrap 61) & 32767 + 1) -> x1 = b
        otherwise ->
            table -~50426241 > (-0xc4d_95ea clamp 0x1..0b10) ^ (q & -255) or b > (b + b) & -w
                yes -> b2 = (~b & 7) mod (w clamp 10..0xb)
                no -> b2 = ~q + (w | w)
    repeat (q clamp -0x10_0000..0b111100000000000000000000) + (b wrap 32) clamp 0..10
        t3 = table
            w & 201933 + x1 >> 62 /= b or -256 clamp 0b0..1 <= 0b11111111111111111111111111111111111111111111111111111111111111 or (0 wrap 1) >> (0b1011011110000100110 << (0x3fff_ffff_ffff_ffff & 31) wrap 5) = - -0x2000000000000001 clamp 255..355 -> (32 ^ 16) - x1
            -(-0b11111 >> (w clamp 0..62)) > -b & (0x6 ^ -0b101000001011111110010111) or ((x1 ^ -255) & (b clamp 0xff..0x100000000ff)) <= b and -(w clamp 0..1099511627776) /= q & 63 * (0xa wrap 20) -> ~~q
            otherwise -> (~q << 0b10)
        w = (w * (b ^ 1048577 wrap 40)) wrap 16
    x4 = b | w >> (32 clamp 0..62)
    (-2147483647 wrap 12) * (w & w) mod ((q + 0b0 wrap 62) clamp 1..255)

calc2(bytes_in) =
    where len(bytes_in) <= 8 bytes and len(bytes_in) mod 2 = 0
    x5 = 1
    a7 = 0x0
    for i6 in 8..2
        table
            (i6 < 4096) -> a7 = a7 + (-1 + -x5)
            otherwise -> nothing
    x8 = scale1((256 clamp 0..16777216 clamp 0..9), a7 ^ len(bytes_in) clamp 0..4095, (scale1(len(bytes_in) clamp 0..9, x5, x5) + (a7 - -10)))
    x9 = ~x5
    x10 = x9
    a12 = 0xff
    for p11 in bytes_in by 2
        x13 = ~a7 wrap 62
        table x5 < x9 or x8 & 1125899906842625 << (x5 mod 32 & 31) >= x5
            yes -> a12 = a12 + scale1(~x9, scale1(x5, x10 wrap 12, x5), x8 wrap 16)
            no -> nothing
    table (0b11111 - 7) >> 62
        0x0 -> ~-27

blob1 = hex "0101"
blob2 = hex ""
check scale1(9, 4095, 1048576) = 0
print calc2(hex ""), calc2(hex "7F 01"), scale1(0, 0, 1048575)
print scale1(0, 4095, 1048576)
print calc2(hex "7f 00 db 01 ff 01 00 80"), scale1(9, 4095, -1048576)
print scale1(9, 4095, 1048576), scale1(9, 0, -1048576)
print scale1(0, 4095, -1048576), scale1(3, 2389, -347642)
print scale1(4, 2047, 0)
print 1 + 1, ((31 clamp -1..99) / (-0b11111 clamp 1..2)) = 3715 * (4096 clamp 0..0) | (0x1000 clamp -1..1) * 0xb20 and not -0b1 * ~0xfff = 4095, 3
print ((-4096 clamp 0x1..0b10) | (1 - -0x7c)) << 3
print 4 mod 0b111 - (4095 | 3986) wrap 40
print calc2(blob2), calc2(hex "00 01 7f ba ff")
print scale1(0, 0, 1048576), scale1(1, 4094, 1)
print calc2(blob1)
