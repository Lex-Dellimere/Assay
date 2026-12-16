layout record big
    kind       8    in 1..3
    size       8 of bytes
    data       size
    mark       8    = 0xff

frame(kind, data) =
    where kind >= 0 and kind <= 9
    where len(data) <= 255 bytes
    record(kind: kind, data: data)

print frame(1, hex "aa")
