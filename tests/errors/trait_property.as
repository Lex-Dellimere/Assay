# an object can only set a property it holds itself

let Shape = new nil { sides: 0 }
let square = new Shape { name: "square" }
square.sides = 4
