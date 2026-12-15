# a named type can hold a test on the value
use math

type nat = int where it >= 0
fn root(n: nat) -> num { math.sqrt(n) }
root(-4)
