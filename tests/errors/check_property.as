# a check that gives a guarded function must hold for every small value

type nat = int where it >= 0
check all a: nat, b: nat -> a - b >= 0
