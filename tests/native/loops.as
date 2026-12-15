def sum_to = fun (n: int): num -> {
    var total = 0;
    for (i in 0..n) { total += i % 7; }
    ret total;
};
def collatz = fun (start: int): int -> {
    var n = start, steps = 0;
    loop (nil; n != 1; nil) {
        n = cond { n % 2 == 0: n / 2, else: 3 * n + 1 };
        steps += 1;
    }
    ret steps;
};
printf("? ? ?\n", sum_to(0), sum_to(1000), sum_to(-5));
printf("? ?\n", collatz(27), collatz(1));
