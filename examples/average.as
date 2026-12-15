# a guard keeps the empty list out, so the division is always by a count above zero

type numbers = array where len(it) > 0 and it.all(fn (x) { type(x) == "number" })

fn average(xs: numbers) -> num { xs.fold(fn (sum, x) { sum + x }, 0) / len(xs) }

check average([1, 2, 3]) == 2
check all xs: numbers -> average(xs) >= xs.sort()[0]

print(average([3, 4, 8]))
