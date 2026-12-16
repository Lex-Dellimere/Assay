span1(w, a, n) =
    where a >= 1 and a <= 1099511627776
    where 0 <= n and n <= 1
    repeat 0b10
        table a > (a wrap 40) >> (~a & 31) and n wrap 1 > 1099511627775 or n < -1099511627776
            no -> return 0b1 + 1 wrap 3
    a

