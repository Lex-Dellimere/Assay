# objects look up missing properties through their trait

let shape = new nil {
    sides: 0,
    describe: fn () { self.sides }
}
let square = new shape { sides: 4 }
let triangle = new shape { sides: 3 }

print("square has {square.describe()} sides")
print("triangle has {triangle.describe()} sides")
