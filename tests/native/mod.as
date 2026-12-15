def rem = fun (a: num, b: num): num -> a % b;
printf("? ? ? ? ? ?\n", rem(7, 3), rem(-7, 3), rem(7, -3), rem(5.5, 2), rem(1, 0), rem(1e300, 7));
def neg = fun (a: num): num -> -a;
printf("? ? ?\n", 1 / neg(0), neg(0 / 0), neg(-0.0) == 0);
