`a map pattern needs each of its keys`

def place = fun (entry) -> {
    def {x, y} = entry;
    ret x + y;
};
printf("?\n", place(["x": 1, "y": 2]));
printf("?\n", place(["x": 1]));
