# a write to a field close to one the record holds gets a hint

type shape = { name: str }

let square = shape { name: "square" }
square.nmae = "box"
