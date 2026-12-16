# four counts of 8 bits each in one number of 32 bits
layout counts big
    a 8
    b 8
    c 8
    d 8

# adds two packs count by count each count is at most 127 so no sum can pass 8 bits
add4(x, y) =
    where x >= 0 and x <= 0xffffffff and x & 0x80808080 = 0
    where y >= 0 and y <= 0xffffffff and y & 0x80808080 = 0
    counts(0,
        a: counts.a(x) + counts.a(y),
        b: counts.b(x) + counts.b(y),
        c: counts.c(x) + counts.c(y),
        d: counts.d(x) + counts.d(y))

# keeps the counts that are set in both
both(x, y) =
    where x >= 0 and x <= 0xffffffff
    where y >= 0 and y <= 0xffffffff
    counts(0,
        a: counts.a(x) & counts.a(y),
        b: counts.b(x) & counts.b(y),
        c: counts.c(x) & counts.c(y),
        d: counts.d(x) & counts.d(y))

# builds a pack from four numbers
make(a, b, c, d) =
    where a >= 0 and a <= 255 and b >= 0 and b <= 255
    where c >= 0 and c <= 255 and d >= 0 and d <= 255
    counts(0, a: a, b: b, c: c, d: d)

# the largest count of a pack
top(x) =
    where x >= 0 and x <= 0xffffffff
    best = counts.a(x)
    table counts.b(x) > best
        yes -> best = counts.b(x)
        no  -> nothing
    table counts.c(x) > best
        yes -> best = counts.c(x)
        no  -> nothing
    table counts.d(x) > best
        yes -> best = counts.d(x)
        no  -> nothing
    best

print add4(0x01020304, 0x10203040), add4(0x7f7f7f7f, 0x7f7f7f7f)
print both(0xff00ff0f, 0x0ff0f0ff)
print make(1, 2, 3, 4), top(make(9, 200, 30, 4))
