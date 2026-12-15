# a guard can be a function that tests the value

fn nat(n: int) { n >= 0 }
fn root(n: nat) -> num { (import "math").sqrt(n) }
root(-4)
