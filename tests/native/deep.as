def down = fun (n: int): int -> cond { n == 0: 0, else: 1 + down(n - 1) };
printf("?\n", down(150000));
printf("?\n", down(300000));
