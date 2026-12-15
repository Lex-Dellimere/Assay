`splits a sum over four tasks and adds up their answers`

def sum_squares = fun (from: int, to: int): num -> {
    var total = 0;
    for (i in from..to) { total += i * i; }
    ret total;
};

def parts = [0, 1, 2, 3].map(fun (k) -> spawn sum_squares(k * 25000, (k + 1) * 25000));
def answer = parts.fold(fun (sum, t) -> sum + t.wait(), 0);
printf("? ?\n", answer, answer == sum_squares(0, 100000));
