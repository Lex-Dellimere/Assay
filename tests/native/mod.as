fn rem(a: num, b: num) -> num { a % b }
print(rem(7, 3), rem(-7, 3), rem(7, -3), rem(5.5, 2), rem(1, 0), rem(1e300, 7))
fn neg(a: num) -> num { -a }
print(1 / neg(0), neg(0 / 0), neg(-0.0) == 0)
