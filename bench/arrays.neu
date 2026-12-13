`arrays: push three million numbers, then add them up`

def run = fun () -> {
    def items = [];
    for (i in 0..3000000) { items.push(i); }
    var total = 0;
    for (x in items) { total += x; }
    ret total;
};

printf("?\n", run());
