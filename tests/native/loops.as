fn sum_to(n: int) -> num {
    var total = 0
    for i in 0..n { total += i % 7 }
    return total
}
fn collatz(start: int) -> int {
    var n = start, steps = 0
    for n != 1 {
        n = when { n % 2 == 0 -> n / 2, else -> 3 * n + 1 }
        steps += 1
    }
    return steps
}
print(sum_to(0), sum_to(1000), sum_to(-5))
print(collatz(27), collatz(1))
