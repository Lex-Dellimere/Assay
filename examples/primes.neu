`prints the primes below 40 by trial division`

def is_prime = fun (n: int): bool -> {
    var d = 2, prime = n > 1;
    loop (nil; prime && d * d <= n; d += 1) {
        prime = n % d != 0;
    }
    ret prime;
};

check is_prime(37) && !is_prime(39);

for (n in 0..40) {
    cond {
        is_prime(n): printf("? ", n);
    }
}
printf("\n");
