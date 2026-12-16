layout pair big
    high 8
    low  8

add2(x, y) =
    where x >= 0 and x <= 0xffff
    where y >= 0 and y <= 0xffff
    pair(high: pair.high(x) + pair.high(y), low: pair.low(x) + pair.low(y))

print add2(1, 2)
