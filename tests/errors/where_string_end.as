# a where test that ends with a string

fn pick(x: int) -> int where x == 1 and "a" == "a" { x }

print(pick(2))
