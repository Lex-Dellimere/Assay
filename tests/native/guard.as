fn half(n: int) -> int { n / 2 }
fn walk(n: int) -> num { when { n < 1 -> 0, else -> half(n) + walk(n - 1) } }
print(walk(1))
