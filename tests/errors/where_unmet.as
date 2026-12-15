# a call that breaks the where of a function is a fault at the call

fn clamp(x: num, lo: num, hi: num) -> num
    where lo <= hi
{
    when { x < lo -> lo, x > hi -> hi, else -> x }
}

print(clamp(1, 5, 2))
