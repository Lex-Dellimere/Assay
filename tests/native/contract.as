# where and gives run in machine code and give the same faults

fn clamp(x: num, lo: num, hi: num) -> num
    where lo <= hi
    gives r: lo <= r and r <= hi
{
    when { x < lo -> lo, x > hi -> hi, else -> x }
}

fn early(n: int) -> int
    gives r: r >= 0
{
    when { n < 0 -> { return 0 }, n > 100 -> { return 100 } }
    return n
}

fn wrong(n: int) -> int
    gives r: r > n
{
    when { n < 5 -> n + 1, else -> n }
}

print(clamp(5, 1, 3), clamp(0, 1, 3), early(-4), early(500), early(7), wrong(1))
print(clamp(1, 5, 2))
