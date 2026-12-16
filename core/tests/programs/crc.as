# crc 8 with polynomial 0x07
step(c) =
    table c & 0x80
        0         -> (c << 1) wrap 8
        otherwise -> ((c << 1) ^ 0x07) wrap 8

crc8(data) =
    where len(data) <= 1500 bytes
    c = 0
    for byte in data by 8
        c = c ^ byte
        repeat 8
            c = step(c)
    c

check crc8("123456789") = 0xf4
print crc8("hello")
