# a named type can hold a test on the value

type nat = int where it >= 0
fn root(n: nat) -> num { (import "math").sqrt(n) }
root(-4)
