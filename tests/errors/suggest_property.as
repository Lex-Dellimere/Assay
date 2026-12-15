# a field close to one of the record gets a hint

type shape = { sides: int, name: str }

let square = shape { sides: 4, name: "square" }
square.side
