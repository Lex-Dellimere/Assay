`a property close to one of a trait gets a hint`

def Shape = new nil { sides: 0 };
def square = new Shape { name: "square" };
square.side;
