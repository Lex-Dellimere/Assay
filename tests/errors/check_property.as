# a check that gives a guarded function must hold for every small value

fn nat(n: int) { n >= 0 }
check all a: nat, b: nat -> a - b >= 0
