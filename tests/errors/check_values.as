# a check that fails shows the value of each part of its claim

fn triple(n: num) -> num { n * 3 }

check triple(4) + 1 == triple(5) - 1
