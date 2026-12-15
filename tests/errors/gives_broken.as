# a result that breaks the gives of a function is a fault in the function

fn bump(n: int) -> int
    gives r: r > n
{
    when { n < 5 -> n + 1, else -> n }
}

print(bump(1))
