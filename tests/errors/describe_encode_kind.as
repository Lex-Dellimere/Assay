# encode refuses a value that is not of the type

type header = { a: u8, b: u8 }
print(header.encode(5))
