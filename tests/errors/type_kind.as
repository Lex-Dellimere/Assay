# a value of the wrong kind for a named type is a load error

type nat = int where it >= 0
fn next(n: nat) -> nat { n + 1 }
next("one")
