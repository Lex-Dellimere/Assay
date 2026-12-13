`a guard keeps the empty list out, so the division is always by a count above zero`

def numbers = fun (xs: array) -> #xs > 0 && xs.all(fun (x) -> type(x) == "number");

def average = fun (xs: numbers): num -> xs.fold(fun (sum, x) -> sum + x, 0) / #xs;

check average([1, 2, 3]) == 2;
check fun (xs: numbers) -> average(xs) >= xs.sort()[0];

printf("?\n", average([3, 4, 8]));
