# encode tests the condition of a narrowed type

type kind = u8 where it < 4
print(kind.encode([9][0]))
