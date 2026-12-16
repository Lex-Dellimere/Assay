# a where that fails shows the value of each part of its test

fn within(x: any, lo: any, hi: any) -> any
    where lo <= x and x <= hi
{
    x
}

print(within(9, 1, 5))
