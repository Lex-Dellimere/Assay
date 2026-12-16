# the first line names the parameter that is 0 in each failing call

fn bump(n: int) -> int
    gives r: r > n
{
    when { n == 0 -> 0, else -> n + 1 }
}

print(bump(1))
