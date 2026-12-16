span1(y, n) =
    where y >= 0 and y <= 65535
    where n >= -128 and n <= 5
    for i2 in 0b1..0x4
        table -n + i2 = y + 0x8 clamp 0..0b1000000000000000000000000
            yes -> n = n * (4294967296 & 0 - (4294967295 | n) wrap 26) wrap 32
            no -> nothing
    -y wrap 32

