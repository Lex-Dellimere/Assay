fn odd(n: int) -> num { when { n == 0 -> 0, else -> even(n - 1) } }
let early = odd(0)
fn even(n: int) -> num { when { n == 0 -> 1, else -> odd(n - 1) } }
print(early, odd(7), even(10001))
fn late(n: int) -> num { missing(n) }
print(try late(1) catch e { "caught" })
fn missing(n: int) -> num { n }
