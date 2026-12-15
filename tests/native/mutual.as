def odd = fun (n: int): num -> cond { n == 0: 0, else: even(n - 1) };
def early = odd(0);
def even = fun (n: int): num -> cond { n == 0: 1, else: odd(n - 1) };
printf("? ? ?\n", early, odd(7), even(10001));
def late = fun (n: int): num -> missing(n);
printf("?\n", try late(1) catch (e) "caught");
def missing = fun (n: int): num -> n;
