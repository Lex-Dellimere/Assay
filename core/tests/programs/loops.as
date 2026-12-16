# every loop ends: it runs over a range of numbers, a count, or the pieces of a run of bits

total(n) =
    where n >= 0 and n <= 1000
    sum = 0
    for i in 1..n
        sum = sum + i
    sum

power(base, n) =
    where base >= 0 and base <= 3
    where n >= 0 and n <= 20
    p = 1
    repeat n
        p = (p * base) clamp 0..3486784401
    p

# the first place of a byte in a run, counted from 1, or 0
find(data, wanted) =
    where len(data) <= 64 bytes
    where wanted >= 0 and wanted <= 255
    at = 0
    for byte in data by 8
        at = at + 1
        table byte = wanted
            yes -> return at
            no  -> nothing
    0

# pieces wider than a byte name their byte order
words(data) =
    where len(data) <= 64 bytes and len(data) mod 32 = 0
    big_sum = 0
    for w in data by 16 big
        big_sum = big_sum + w
    little_sum = 0
    for w in data by 16 little
        little_sum = little_sum + w
    wide = 0
    for w in data by 32 big
        wide = wide ^ w
    big_sum * 1000000 + little_sum + wide mod 7

# a loop inside a loop
grid(n) =
    where n >= 0 and n <= 12
    cells = 0
    for row in 1..n
        for col in 1..row
            cells = cells + row * col
    cells

print total(0), total(1), total(100), total(1000)
print power(2, 10), power(3, 20), power(0, 0)
print find("hello", 0x6c), find("hello", 0x7a), find("", 1)
print words(hex "0102 0304 0506 0708")
print grid(0), grid(3), grid(12)
