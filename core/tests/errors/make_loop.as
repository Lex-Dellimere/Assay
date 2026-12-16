layout record big
    kind       8    in 1..3
    size       8 of bytes
    data       size
    mark       8    = 0xff

all(data) =
    where len(data) <= 8 bytes
    last = hex ""
    for b in data by 8
        last = record(kind: 1, data: data)
    len(last)

print all(hex "aabb")
