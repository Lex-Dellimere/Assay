# prints the primes below 40 by trial division

fn is_prime(n: int) -> bool {
    var d = 2, prime = n > 1
    for prime and d * d <= n {
        prime = n % d != 0
        d += 1
    }
    return prime
}

check is_prime(37) and not is_prime(39)

let io = import "io"
for n in 0..40 {
    when {
        is_prime(n) -> io.write(n, " ")
    }
}
print()
