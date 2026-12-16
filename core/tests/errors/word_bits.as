layout rec big
    size 8 of bytes
    data size

f(word) =
    where word >= 0 and word <= 255
    table word
        rec(r) -> r.size
        otherwise -> 0

print f(3)
