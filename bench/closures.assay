`closures: make 300000 counters and call each three times`

def make = fun (step) -> {
    var n = 0;
    ret fun () -> { n += step; ret n; };
};

def run = fun () -> {
    var total = 0;
    for (i in 0..300000) {
        def next = make(i % 3);
        next();
        next();
        total += next();
    }
    ret total;
};

printf("?\n", run());
