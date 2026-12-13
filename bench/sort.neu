`sort: 300000 numbers from a fixed generator, in the order the library sorts them`

def run = fun () -> {
    def items = [];
    var seed = 42;
    for (i in 0..300000) {
        seed = (seed * 69069 + 12345) % 2147483648;
        items.push(seed);
    }
    items.sort();
    ret items[150000];
};

printf("?\n", run());
