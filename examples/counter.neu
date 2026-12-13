`closures keep the variables they capture`

def make_counter = fun () -> {
    var n = 0;
    ret fun () -> {
        n += 1;
        ret n;
    };
};

def next = make_counter();
next();
printf("count is ?\n", next());
