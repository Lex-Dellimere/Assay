`the check pass finds a result that breaks its guard before the program starts`

def describe = fun (n: int): str -> cond { n == 0: "zero", else: n };
printf("this line never runs\n");
