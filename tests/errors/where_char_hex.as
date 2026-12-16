# a where test that starts with a hex number and ends with a character

fn pick(x: int) -> int where 0xFF == x and x == 'a' { x }

print(pick(2))
