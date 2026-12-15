# the position of decode_at is a whole number

type header = { a: u8 }
print(header.decode_at("ab", 0.5))
