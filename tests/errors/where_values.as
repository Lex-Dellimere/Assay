# a where that fails shows the value of each part of its test

fn within(x: num, lo: num, hi: num) -> num
    where lo <= x and x <= hi
{
    x
}

print(within(9, 1, 5))
