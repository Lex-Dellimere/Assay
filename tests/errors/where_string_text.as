# a where test that starts and ends with a string

fn pick(x: int) -> int where "{x}" == "1" { x }

print(pick(2))
