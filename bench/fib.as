# calls: seven million calls that add up to fib(32)

fn fib(n: int) -> int { when { n < 2 -> n, else -> fib(n - 1) + fib(n - 2) } }

print(fib(32))
