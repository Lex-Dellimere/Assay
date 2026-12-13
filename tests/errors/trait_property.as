`an object can only set a property it holds itself`

def Shape = new nil { sides: 0 };
def square = new Shape { name: "square" };
square.sides = 4;
