# objects look up missing properties through their trait

let Shape = new nil {
    sides: 0,
    describe: fn () { self.sides }
}
let Square = new Shape { sides: 4 }
let Triangle = new Shape { sides: 3 }

print("square has {Square.describe()} sides")
print("triangle has {Triangle.describe()} sides")
