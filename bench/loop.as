`arithmetic: ten million passes of a loop that adds a remainder`

def run = fun () -> {
    var sum = 0;
    for (i in 0..10000000) { sum += i % 7; }
    ret sum;
};

printf("?\n", run());
