fn down(n: int) -> int { when { n == 0 -> 0, else -> 1 + down(n - 1) } }
print(down(150000))
print(down(300000))
