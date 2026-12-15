# a type wider than a byte has no layout until a record gives it a byte order

print(u16.encode(1))
