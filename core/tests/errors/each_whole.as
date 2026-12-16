sum(data) =
    where len(data) <= 9 bytes
    total = 0
    for w in data by 24 big
        total = total + w
    total
print sum("abc")
