fn keep(n: int) -> int { n }
fn count(n: int) -> int { when { n < 1 -> 0, else -> 1 + count(n - 1) } }
print(keep(9223372036854774784), keep(-9223372036854775808), count(3))
