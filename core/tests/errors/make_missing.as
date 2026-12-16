layout record big
    kind       8    in 1..3
    size       8 of bytes
    data       size
    mark       8    = 0xff

frame(data) =
    where len(data) <= 255 bytes
    record(data: data)

print frame(hex "aa")
