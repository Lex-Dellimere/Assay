# an object can only set a property it holds itself

let shape = new nil { sides: 0 }
let square = new shape { name: "square" }
square.sides = 4
