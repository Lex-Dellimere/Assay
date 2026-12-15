# a record that sits in another record takes its order, and the outer one must have one

type inner = { a: u16 }
type outer = { part: inner, b: u8 }
print(1)
