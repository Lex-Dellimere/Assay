# one step of a crc with the polynomial 0x07
step(c) =
    where c >= 0 and c <= 255
    table c & 0x80
        0         -> (c << 1) wrap 8
        otherwise -> ((c << 1) ^ 0x07) wrap 8

print step(0x31), step(0x80)
