# a check that is false stops the program before it starts

fn double(n: num) -> num { n + n }
check double(2) == 5
print("this line never runs")
