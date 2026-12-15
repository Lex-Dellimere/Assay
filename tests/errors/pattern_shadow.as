`a pattern cannot define a name that is visible`

def total = 3;
def report = fun (pair) -> {
    def [count, total] = pair;
    ret count + total;
};
