`objects look up missing properties through their trait`

def Shape = new nil {
    sides: 0,
    describe: fun () -> self.sides
};
def Square = new Shape { sides: 4 };
def Triangle = new Shape { sides: 3 };

printf("square has ? sides\n", Square.describe());
printf("triangle has ? sides\n", Triangle.describe());
