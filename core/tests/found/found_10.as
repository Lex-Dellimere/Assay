gauge2(m) =
    where m >= 1 and m <= 2147483647
    acc4 = 100
    acc6 = 0
    for idx5 in 0..(m clamp 1..1) * m & (-75098784 * acc4) wrap 2
        table idx5
            0x0 -> return (acc4 clamp -256..256) * acc4 + m
    acc9 = 255
    -256 & 137438953471 / (acc9 & 65535 + 1) >> ((acc6 wrap 39) + acc4 clamp 0..31)

