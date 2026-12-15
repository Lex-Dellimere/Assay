# the check pass finds a result that breaks its guard before the program starts

fn describe(n: int) -> str { when { n == 0 -> "zero", else -> n } }
print("this line never runs")
