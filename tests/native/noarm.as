def pick = fun (n: int): num -> cond { n > 0: 1, n < 0: -1 };
printf("?\n", pick(3));
printf("?\n", pick(0));
