# prints the first ten Fibonacci numbers

type nat = int where it >= 0

fn fib(n: nat) -> nat {
    when {
        n < 2 -> n
        else -> fib(n - 1) + fib(n - 2)
    }
}

check fib(10) == 55

for i in 0..10 {
    print(fib(i))
}
