step1(x, y) =
    where 0 <= x and x <= 1099511627776
    acc1 = 255
    for idx4 in 0..(0b111 wrap 12) * (acc1 | x) clamp 0..100
        table
            otherwise -> return -~idx4
    x * ~5

