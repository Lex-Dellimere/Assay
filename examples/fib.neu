`prints the first ten Fibonacci numbers`

def nat = fun (n: int) -> n >= 0;

def fib = fun (n: nat): nat -> cond {
    n < 2: n,
    else: fib(n - 1) + fib(n - 2)
};

check fib(10) == 55;

for (i in 0..10) {
    printf("?\n", fib(i));
}
