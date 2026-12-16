f(a) =
    where a >= 0 and a <= 9
    x = a + 1
    y = x * 2
    x = 7
    a = 3
    y

h(data, other) =
    where len(data) <= 4 bytes and len(other) = 4 bytes
    n = len(data)
    data = other
    n

k(data, other) =
    where len(data) <= 4 bytes and len(other) = 4 bytes
    view = data
    n = len(view)
    view = other
    n

print f(2), h(hex "01", hex "01020304"), k(hex "01", hex "01020304")
