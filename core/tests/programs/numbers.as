# numbers are whole and exact, and each operator has one meaning
print 7 + 3 * 2, 7 - 10, 7 * -3
print 17 / 5, 17 mod 5, 1 << 10, 1024 >> 3
print 0xff & 0x0f, 0xf0 | 0x0f, 0xff ^ 0x0f, ~5
print 300 wrap 8, -1 wrap 8, 300 clamp 0..255, -5 clamp 0..255
print 2 < 3, 3 <= 3, 4 > 5, 5 >= 6, 7 = 7, 7 /= 7
print 1 < 2 and 2 < 3, 1 > 2 or 2 > 3, not 1 > 2
print 10.0.0.1, 0b1010, 0x1_0000, 20 bytes

mtu = 1500 bytes
half(x) = x / 2
print half(mtu)

# the same definition serves numbers of any size, each use with its own widths
double(x) = x + x
print double(100), double(100000), double(-7)

mix(a, b) =
    low = a & 0xff
    high = (b & 0xff) << 8
    high | low
print mix(0x1234, 0xabcd)
