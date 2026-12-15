def half = fun (n: int): int -> n / 2;
def walk = fun (n: int): num -> cond { n < 1: 0, else: half(n) + walk(n - 1) };
printf("?\n", walk(1));
