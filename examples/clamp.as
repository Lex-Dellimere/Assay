# where holds a test on the arguments and gives one on the result, and the loader tries both

fn clamp(x: num, lo: num, hi: num) -> num
    where lo <= hi
    gives r: lo <= r and r <= hi
{
    when {
        x < lo -> lo
        x > hi -> hi
        else -> x
    }
}

check clamp(5, 0, 3) == 3
check all x: num, lo: num, hi: num ->
    lo > hi or clamp(clamp(x, lo, hi), lo, hi) == clamp(x, lo, hi)

print(clamp(15, 0, 10), clamp(-4, 0, 10), clamp(7, 0, 10))
